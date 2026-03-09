import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { RtcTokenBuilder, RtcRole } from 'agora-access-token';

admin.initializeApp();

const AGORA_APP_ID = functions.config().agora?.app_id ?? process.env.AGORA_APP_ID ?? '';
const AGORA_APP_CERTIFICATE = functions.config().agora?.app_certificate ?? process.env.AGORA_APP_CERTIFICATE ?? '';

// ── Agora Token Generator ──────────────────────────────────────────────────────
// Callable: generateAgoraToken({ channelName: string, uid: number })
export const generateAgoraToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required.');
  }

  const { channelName, uid } = data as { channelName: string; uid: number };
  if (!channelName || !uid) {
    throw new functions.https.HttpsError('invalid-argument', 'channelName and uid are required.');
  }

  const expirationTimeInSeconds = 3600; // 1 hour
  const currentTimestamp = Math.floor(Date.now() / 1000);
  const privilegeExpiredTs = currentTimestamp + expirationTimeInSeconds;

  const token = RtcTokenBuilder.buildTokenWithUid(
    AGORA_APP_ID,
    AGORA_APP_CERTIFICATE,
    channelName,
    uid,
    RtcRole.PUBLISHER,
    privilegeExpiredTs,
  );

  return { token, expiresAt: privilegeExpiredTs };
});

// ── Call notification — triggered when couple's activeCallType changes ─────────
export const onCallInitiated = functions.firestore
  .document('couples/{coupleId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    const callTypeChanged =
      before.activeCallType == null && after.activeCallType != null;
    if (!callTypeChanged) return;

    const initiatorId: string = after.callInitiatorId;
    const coupleId: string = context.params.coupleId;
    const members: string[] = after.members ?? [];
    const partnerUid = members.find((uid) => uid !== initiatorId);
    if (!partnerUid) return;

    // Get initiator info
    const initiatorDoc = await admin.firestore().collection('users').doc(initiatorId).get();
    const initiatorName: string = initiatorDoc.data()?.name ?? 'Someone';

    // Get partner FCM token
    const partnerDoc = await admin.firestore().collection('users').doc(partnerUid).get();
    const fcmToken: string | undefined = partnerDoc.data()?.fcmToken;
    if (!fcmToken) return;

    const isVideo = after.activeCallType === 'video';

    await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: `${initiatorName} is calling you ${isVideo ? '📹' : '🎙️'}`,
        body: `Tap to answer the ${isVideo ? 'video' : 'voice'} call`,
      },
      data: {
        type: 'CALL_INVITE',
        callType: after.activeCallType,
        callerUid: initiatorId,
        callerName: initiatorName,
        callerAvatarUrl: initiatorDoc.data()?.avatarUrl ?? '',
        channelName: after.callChannelName ?? `call_${coupleId}`,
        coupleId,
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'twohearts_calls',
          priority: 'max',
          sound: 'default',
          vibrateTimingsMillis: [0, 500, 250, 500],
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
            contentAvailable: true,
          },
        },
        headers: {
          'apns-priority': '10',
        },
      },
    });
  });

// ── Game invite notification — triggered when a game session is created ────────
export const onGameSessionCreated = functions.firestore
  .document('couples/{coupleId}/game_sessions/{sessionId}')
  .onCreate(async (snap, context) => {
    const session = snap.data();
    const coupleId: string = context.params.coupleId;
    const initiatorId: string = session.initiatorId ?? '';
    const members: string[] = [];

    // Get couple members
    const coupleDoc = await admin.firestore().collection('couples').doc(coupleId).get();
    const coupleData = coupleDoc.data();
    if (!coupleData) return;
    members.push(...(coupleData.members ?? []));

    const partnerUid = members.find((uid) => uid !== initiatorId);
    if (!partnerUid) return;

    const initiatorDoc = await admin.firestore().collection('users').doc(initiatorId).get();
    const initiatorName: string = initiatorDoc.data()?.name ?? 'Someone';

    const partnerDoc = await admin.firestore().collection('users').doc(partnerUid).get();
    const fcmToken: string | undefined = partnerDoc.data()?.fcmToken;
    if (!fcmToken) return;

    const gameLabel: Record<string, string> = {
      truthOrDare: 'Truth or Dare 🎭',
      wouldYouRather: 'Would You Rather 🤔',
      coupleQuiz: 'Couple Quiz 💝',
    };

    await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: `${initiatorName} wants to play!`,
        body: `${initiatorName} started a game of ${gameLabel[session.gameType] ?? 'Games 🎮'}. Join them!`,
      },
      data: {
        type: 'GAME_INVITE',
        gameType: session.gameType,
        coupleId,
      },
      android: { priority: 'high' },
    });
  });

// ── Cleanup expired invite codes (runs daily) ─────────────────────────────────
export const cleanupExpiredInvites = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async () => {
    const cutoff = admin.firestore.Timestamp.fromDate(
      new Date(Date.now() - 48 * 60 * 60 * 1000),
    );
    const snap = await admin
      .firestore()
      .collection('couples')
      .where('inviteStatus', '==', 'pending')
      .where('inviteCreatedAt', '<', cutoff)
      .get();

    const batch = admin.firestore().batch();
    snap.docs.forEach((doc) => {
      batch.update(doc.ref, { inviteStatus: 'expired', inviteCode: null });
    });
    await batch.commit();
    functions.logger.log(`Expired ${snap.size} invite codes`);
  });
