import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../models/sat_models.dart';
import '../utils/member_id.dart';
import '../utils/sat_progress.dart';
import '../utils/usage_limits.dart';
import 'crisis_detection_service.dart';
import 'gamification_service.dart';

/// All Firestore reads and writes are scoped to `users/{uid}/**`.
/// Every public method takes a `uid` parameter — callers must supply
/// the signed-in user's UID so the service remains stateless.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;

  // ─── Collection refs ──────────────────────────────────────────────────────

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _sub(String uid, String col) =>
      _userDoc(uid).collection(col);

  // ─── Profile ──────────────────────────────────────────────────────────────

  Stream<UserProfile?> profileStream(String uid) =>
      _userDoc(uid).snapshots().map((snap) {
        if (!snap.exists || snap.data() == null) return null;
        return UserProfile.fromJson(snap.data()!);
      });

  Future<void> saveProfile(String uid, UserProfile p) =>
      _userDoc(uid).set(p.toJson(), SetOptions(merge: true));

  // ─── Cookie Consent ───────────────────────────────────────────────────────

  Stream<CookieConsent?> cookieConsentStream(String uid) =>
      _userDoc(uid).snapshots().map((snap) {
        final data = snap.data();
        if (!snap.exists || data == null || data['cookieConsent'] == null) {
          return null;
        }
        return CookieConsent.fromJson(
          Map<String, dynamic>.from(data['cookieConsent'] as Map),
        );
      });

  Future<void> saveCookieConsent(String uid, CookieConsent consent) => _userDoc(
    uid,
  ).set({'cookieConsent': consent.toJson()}, SetOptions(merge: true));

  // ─── Subjects ─────────────────────────────────────────────────────────────

  Stream<List<Subject>> subjectsStream(String uid) => _sub(uid, 'subjects')
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map((d) => Subject.fromMap(d.id, d.data())).toList());

  Future<DocumentReference> addSubject(String uid, Subject s) =>
      _sub(uid, 'subjects').add(s.toMap());

  Future<void> updateSubject(String uid, Subject s) =>
      _sub(uid, 'subjects').doc(s.id).update(s.toMap());

  Future<void> deleteSubject(String uid, String id) =>
      _sub(uid, 'subjects').doc(id).delete();

  // ─── Achievements ─────────────────────────────────────────────────────────

  Stream<List<Achievement>> achievementsStream(String uid) =>
      _sub(uid, 'achievements')
          .orderBy('dateMs', descending: true)
          .snapshots()
          .map(
            (s) =>
                s.docs.map((d) => Achievement.fromMap(d.id, d.data())).toList(),
          );

  Future<DocumentReference> addAchievement(String uid, Achievement a) =>
      _sub(uid, 'achievements').add(a.toMap());

  Future<void> updateAchievement(String uid, Achievement a) =>
      _sub(uid, 'achievements').doc(a.id).update(a.toMap());

  Future<void> deleteAchievement(String uid, String id) =>
      _sub(uid, 'achievements').doc(id).delete();

  // ─── Leadership Roles ─────────────────────────────────────────────────────

  Stream<List<LeadershipRole>> leadershipStream(String uid) =>
      _sub(uid, 'leadership')
          .orderBy('role')
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => LeadershipRole.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<DocumentReference> addLeadershipRole(String uid, LeadershipRole r) =>
      _sub(uid, 'leadership').add(r.toMap());

  Future<void> updateLeadershipRole(String uid, LeadershipRole r) =>
      _sub(uid, 'leadership').doc(r.id).update(r.toMap());

  Future<void> deleteLeadershipRole(String uid, String id) =>
      _sub(uid, 'leadership').doc(id).delete();

  // ─── My Competitions ──────────────────────────────────────────────────────

  /// Document ID is derived deterministically from the competition name so
  /// save() is idempotent and remove() doesn't need to know a Firestore ID.
  static String _compDocId(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

  Stream<List<MyCompetition>> myCompetitionsStream(String uid) =>
      _sub(uid, 'myCompetitions')
          .orderBy('deadlineMs')
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => MyCompetition.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> saveMyCompetition(String uid, MyCompetition c) =>
      _sub(uid, 'myCompetitions').doc(_compDocId(c.name)).set(c.toMap());

  Future<void> removeMyCompetition(String uid, String name) =>
      _sub(uid, 'myCompetitions').doc(_compDocId(name)).delete();

  // ─── Portfolio ───────────────────────────────────────────────────────────────

  DocumentReference<Map<String, dynamic>> _portfolioDoc(String uid) =>
      _db.collection('portfolio').doc(uid);

  Future<void> publishPortfolio(String uid, PortfolioSnapshot snap) =>
      _portfolioDoc(uid).set(snap.toMap());

  Stream<PortfolioSnapshot?> portfolioStream(String uid) =>
      _portfolioDoc(uid).snapshots().map(
        (snap) => snap.exists && snap.data() != null
            ? PortfolioSnapshot.fromMap(snap.data()!)
            : null,
      );

  // ─── LOR Tokens ──────────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _lorTokensCol =>
      _db.collection('lor_tokens');

  Future<void> saveLorToken(LorToken token) =>
      _lorTokensCol.doc(token.token).set(token.toMap());

  Future<void> updateLorToken(String token, Map<String, dynamic> fields) =>
      _lorTokensCol.doc(token).update(fields);

  Stream<List<LorToken>> lorTokensForUserStream(String uid) => _lorTokensCol
      .where('uid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => LorToken.fromMap(d.id, d.data())).toList());

  Stream<LorToken?> lorTokenStream(String token) => _lorTokensCol
      .doc(token)
      .snapshots()
      .map(
        (snap) => snap.exists && snap.data() != null
            ? LorToken.fromMap(snap.id, snap.data()!)
            : null,
      );

  // ─── GCI Score ───────────────────────────────────────────────────────────────
  // The GCI score itself is stored as fields on the existing users/{uid}
  // profile document (merge:true, so existing fields are untouched). The
  // public gci_leaderboard/{uid} document is written only when the student
  // has opted in to leaderboards and chosen a display name (see
  // UserProfile.leaderboardOptIn / leaderboardName) - it is deleted instead
  // when leaderboardName is null, so an opted-out student never has a public
  // entry lying around.

  Future<void> saveGciEntry({
    required String uid,
    required int score,
    required String schoolYear,
    required List<String> interests,
    required int subjectCount,
    required int achievementCount,
    required int leadershipCount,
    required int competitionCount,
    required int coachCount,
    required String? leaderboardName,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _userDoc(
      uid,
    ).set({'gciScore': score, 'gciUpdatedAt': now}, SetOptions(merge: true));

    final leaderboardDoc = _db.collection('gci_leaderboard').doc(uid);
    if (leaderboardName == null || leaderboardName.isEmpty) {
      await leaderboardDoc.delete();
      return;
    }
    await leaderboardDoc.set(
      GciLeaderboardEntry(
        uid: uid,
        leaderboardName: leaderboardName,
        gciScore: score,
        schoolYear: schoolYear,
        interests: interests,
        subjectCount: subjectCount,
        achievementCount: achievementCount,
        leadershipCount: leadershipCount,
        competitionCount: competitionCount,
        coachCount: coachCount,
      ).toMap(),
    );
  }

  /// Removes this student's public leaderboard entry without touching their
  /// private gciScore fields on users/{uid}. Used when opting out from
  /// Settings so the entry disappears immediately, rather than waiting for
  /// the next time the GCI screen happens to recompute and save.
  Future<void> deleteGciLeaderboardEntry(String uid) =>
      _db.collection('gci_leaderboard').doc(uid).delete();

  // Only entries carrying a non-empty leaderboardName are surfaced - older
  // documents written before this feature existed may still contain the
  // real profile name and must never reach the UI. There is no Firestore
  // index deployed for a server-side "field exists" filter alongside the
  // score ordering, so this filters the fetched page client-side instead.
  Stream<List<GciLeaderboardEntry>> gciLeaderboardStream() => _db
      .collection('gci_leaderboard')
      .orderBy('gciScore', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (s) => s.docs
            .where(
              (d) => (d.data()['leaderboardName'] as String? ?? '').isNotEmpty,
            )
            .map((d) => GciLeaderboardEntry.fromMap(d.id, d.data()))
            .toList(),
      );

  // ─── Leaderboard display name uniqueness ────────────────────────────────────
  // leaderboard_names/{lowercaseName} holds only a uid field, claimed inside
  // a transaction so two students can never claim the same name at once.

  Future<void> claimLeaderboardName(String uid, String name) async {
    final ref = _db.collection('leaderboard_names').doc(name.toLowerCase());
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists && snap.data()?['uid'] != uid) {
        throw LeaderboardNameTakenException();
      }
      tx.set(ref, {'uid': uid});
    });
  }

  Future<void> releaseLeaderboardName(String name) async {
    if (name.isEmpty) return;
    await _db.collection('leaderboard_names').doc(name.toLowerCase()).delete();
  }

  // ─── Public Member ID ───────────────────────────────────────────────────────
  // member_ids/{memberId} holds only a uid field, claimed once lazily when a
  // profile loads with no memberId yet. Write-once from the client's side:
  // firestore.rules forbids changing or removing memberId once set on the
  // user document, so a successful claim here is permanent.

  // In-memory guard so a burst of profileProvider rebuilds for the same uid
  // (which can happen before the written memberId round-trips back through
  // the snapshot stream) never starts a second concurrent claim attempt.
  final Set<String> _claimingMemberIdUids = {};

  // Per-uid count of failed claim attempts this app session. memberIdClaimProvider
  // calls claimMemberIdIfNeeded on every profile emission while memberId is
  // still null, so without this cap a persistent failure (permission error,
  // offline, exhausted random retries) would retry on every rebuild forever.
  final Map<String, int> _failedMemberIdClaimAttempts = {};
  static const _maxFailedMemberIdClaimAttempts = 3;

  Future<void> claimMemberIdIfNeeded(String uid) async {
    if (_claimingMemberIdUids.contains(uid)) return;
    if ((_failedMemberIdClaimAttempts[uid] ?? 0) >=
        _maxFailedMemberIdClaimAttempts) {
      return;
    }
    _claimingMemberIdUids.add(uid);
    try {
      final current = await _userDoc(uid).get();
      if (current.data()?['memberId'] != null) return;

      for (var attempt = 0; attempt < 5; attempt++) {
        final candidate = generateMemberId();
        final nameRef = _db.collection('member_ids').doc(candidate);
        try {
          await _db.runTransaction((tx) async {
            final snap = await tx.get(nameRef);
            if (snap.exists) {
              throw MemberIdTakenException();
            }
            tx.set(nameRef, {'uid': uid});
            tx.update(_userDoc(uid), {'memberId': candidate});
          });
          return;
        } on MemberIdTakenException {
          continue;
        }
      }
      // Exhausted 5 random candidates without finding a free one. Given the
      // alphabet size this should not happen in practice, but it still
      // counts as a failed attempt so a persistently unlucky session stops
      // retrying rather than hammering Firestore every time the profile
      // stream emits.
      _recordFailedMemberIdClaim(uid, 'exhausted candidate retries');
    } catch (e) {
      _recordFailedMemberIdClaim(uid, e.toString());
    } finally {
      _claimingMemberIdUids.remove(uid);
    }
  }

  void _recordFailedMemberIdClaim(String uid, String reason) {
    final count = (_failedMemberIdClaimAttempts[uid] ?? 0) + 1;
    _failedMemberIdClaimAttempts[uid] = count;
    logError(
      'claimMemberIdIfNeeded ($uid, attempt $count/$_maxFailedMemberIdClaimAttempts)',
      reason,
    );
  }

  // ─── Soft usage limits (free vs paid, stage 1: AI Coach only) ──────────────
  // config/limits holds the free monthly limit per feature (admin-written in
  // the console, read-only to clients). entitlements/{uid} holds the plan
  // (admin-written, readable only by that user; a missing doc means free).
  // users/{uid}/usage/{feature_yyyyMM} holds a single count field, incremented
  // in a transaction; firestore.rules refuses to create or update it past the
  // configured limit, so the counter is the actual enforcement point.

  Stream<Map<String, dynamic>?> limitsConfigStream() =>
      _db.collection('config').doc('limits').snapshots().map((s) => s.data());

  Stream<String?> entitlementPlanStream(String uid) => _db
      .collection('entitlements')
      .doc(uid)
      .snapshots()
      .map((s) => s.data()?['plan'] as String?);

  Stream<int> usageCountStream(String uid, String feature) {
    final docId = usageDocId(feature, DateTime.now().toUtc());
    return _sub(uid, 'usage').doc(docId).snapshots().map((s) {
      final count = s.data()?['count'];
      return count is int ? count : 0;
    });
  }

  /// Increments this month's usage counter for [feature]. Throws
  /// [UsageLimitReachedException] when firestore.rules refuses the write
  /// because the free limit has already been reached (and the caller is not
  /// on a paid plan); rethrows any other Firestore error unchanged.
  Future<void> incrementUsage(String uid, String feature) async {
    final docId = usageDocId(feature, DateTime.now().toUtc());
    final ref = _sub(uid, 'usage').doc(docId);
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final current = snap.data()?['count'];
        if (!snap.exists) {
          tx.set(ref, {'count': 1});
        } else {
          tx.update(ref, {'count': (current is int ? current : 0) + 1});
        }
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw UsageLimitReachedException();
      }
      rethrow;
    }
  }

  // ─── Study Battle Results ───────────────────────────────────────────────────
  // Each attempt writes its own document (unlike gci_leaderboard's one-per-user
  // doc), so this collection uses auto-generated IDs via .add().

  CollectionReference<Map<String, dynamic>> get _studyBattleResultsCol =>
      _db.collection('study_battle_results');

  /// Writes a publicly readable leaderboard entry for this attempt.
  /// Callers must only call this when the student has opted in and chosen a
  /// leaderboard name - see study_battle_screen.dart, which skips this call
  /// entirely for an opted-out student so no publicly readable document is
  /// ever created for them.
  Future<void> saveStudyBattleResult({
    required String uid,
    required String quizId,
    required int score,
    required int correctCount,
    required int totalQuestions,
    required String leaderboardName,
  }) => _studyBattleResultsCol.add({
    'uid': uid,
    'quizId': quizId,
    'score': score,
    'correctCount': correctCount,
    'totalQuestions': totalQuestions,
    'leaderboardName': leaderboardName,
    'completedAt': FieldValue.serverTimestamp(),
  });

  /// Deletes this user's existing results for [quizId] — each attempt is its
  /// own auto-ID document (see the class comment above), so unlike
  /// saveMyCompetition/saveMyScholarship there's no deterministic doc ID to
  /// overwrite. Used by the dev demo seeder to stay idempotent on repeat
  /// runs; real gameplay should never call this.
  Future<void> deleteStudyBattleResultsFor({
    required String uid,
    required String quizId,
  }) async {
    final existing = await _studyBattleResultsCol
        .where('uid', isEqualTo: uid)
        .where('quizId', isEqualTo: quizId)
        .get();
    for (final doc in existing.docs) {
      await doc.reference.delete();
    }
  }

  StudyBattleResult _battleResultFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
  ) {
    final data = Map<String, dynamic>.from(d.data());
    final ts = data['completedAt'];
    data['completedAtMs'] = ts is Timestamp
        ? ts.millisecondsSinceEpoch
        : DateTime.now().millisecondsSinceEpoch;
    return StudyBattleResult.fromMap(d.id, data);
  }

  // Only entries carrying a non-empty leaderboardName are surfaced - see the
  // matching comment on gciLeaderboardStream above for why this filters the
  // fetched page client-side rather than in the Firestore query itself.
  Stream<List<StudyBattleResult>> studyBattleAllTimeLeaderboardStream(
    String quizId,
  ) => _studyBattleResultsCol
      .where('quizId', isEqualTo: quizId)
      .orderBy('score', descending: true)
      .limit(20)
      .snapshots()
      .map(
        (s) => s.docs
            .where(
              (d) => (d.data()['leaderboardName'] as String? ?? '').isNotEmpty,
            )
            .map(_battleResultFromDoc)
            .toList(),
      );

  // Firestore requires the first orderBy to match a range-filtered field, so
  // a direct `.orderBy('score')` after the `completedAt` range filter isn't
  // possible without a composite index ordered by completedAt first (which
  // would sort by the wrong field). Instead this orders by completedAt,
  // fetches the (small) weekly result set, then re-sorts by score client-side.
  Stream<List<StudyBattleResult>> studyBattleWeeklyLeaderboardStream(
    String quizId,
  ) {
    final cutoff = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(days: 7)),
    );
    return _studyBattleResultsCol
        .where('quizId', isEqualTo: quizId)
        .where('completedAt', isGreaterThanOrEqualTo: cutoff)
        .orderBy('completedAt')
        .snapshots()
        .map((s) {
          final results =
              s.docs
                  .where(
                    (d) =>
                        (d.data()['leaderboardName'] as String? ?? '')
                            .isNotEmpty,
                  )
                  .map(_battleResultFromDoc)
                  .toList()
                ..sort((a, b) => b.score.compareTo(a.score));
          return results.take(20).toList();
        });
  }

  // ─── Peer Rescue (anonymous help requests) ────────────────────────────────
  // Top-level /peer_rescue_requests/{id} with a /replies subcollection, same
  // shape as study_battle_results. Every write path checks
  // CrisisDetectionService first and throws CrisisContentBlockedException
  // instead of writing if flagged — the UI catches that and shows the shared
  // crisis response rather than posting the content.
  //
  // Neither the request nor the reply document ever carries a `uid` — these
  // are readable by any signed-in user, so authorship never lands on them at
  // all. Instead, each create writes a second, sibling document to
  // peer_rescue_identity_map/{contentId} (client create-only — see
  // firestore.rules, no client can ever read that collection back) so
  // authorship is recoverable for moderation via the Firebase Console, and
  // so security rules can authorize owner-only actions (e.g. resolving a
  // request) via a get() lookup without the public document ever exposing
  // who posted it. Both documents are written in one batch so they can't
  // end up out of sync.

  CollectionReference<Map<String, dynamic>> get _peerRescueRequestsCol =>
      _db.collection('peer_rescue_requests');

  CollectionReference<Map<String, dynamic>> _peerRescueRepliesCol(
    String requestId,
  ) => _peerRescueRequestsCol.doc(requestId).collection('replies');

  CollectionReference<Map<String, dynamic>> get _peerRescueIdentityMapCol =>
      _db.collection('peer_rescue_identity_map');

  PeerRescueRequest _peerRescueRequestFromData(
    String id,
    Map<String, dynamic> raw,
  ) {
    final data = Map<String, dynamic>.from(raw);
    final ts = data['createdAt'];
    data['createdAtMs'] = ts is Timestamp
        ? ts.millisecondsSinceEpoch
        : DateTime.now().millisecondsSinceEpoch;
    return PeerRescueRequest.fromMap(id, data);
  }

  PeerRescueReply _peerRescueReplyFromData(
    String id,
    Map<String, dynamic> raw,
  ) {
    final data = Map<String, dynamic>.from(raw);
    final ts = data['createdAt'];
    data['createdAtMs'] = ts is Timestamp
        ? ts.millisecondsSinceEpoch
        : DateTime.now().millisecondsSinceEpoch;
    return PeerRescueReply.fromMap(id, data);
  }

  Stream<List<PeerRescueRequest>> peerRescueOpenRequestsStream() =>
      _peerRescueRequestsCol
          .where('status', isEqualTo: PeerRescueStatus.open.name)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => _peerRescueRequestFromData(d.id, d.data()))
                .toList(),
          );

  Stream<PeerRescueRequest?> peerRescueRequestStream(String requestId) =>
      _peerRescueRequestsCol.doc(requestId).snapshots().map(
        (d) => d.exists ? _peerRescueRequestFromData(d.id, d.data()!) : null,
      );

  Stream<List<PeerRescueReply>> peerRescueRepliesStream(String requestId) =>
      _peerRescueRepliesCol(requestId)
          .orderBy('createdAt')
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => _peerRescueReplyFromData(d.id, d.data()))
                .toList(),
          );

  /// Throws [CrisisContentBlockedException] instead of writing if [text]
  /// trips the shared crisis-language check. Writes the public (uid-free)
  /// request, its identity-map entry, and a private users/{uid}/peerRescuePosts
  /// marker (so this client can recognize its own request later, e.g. to
  /// show the "Mark Resolved" action) in a single atomic batch.
  Future<void> createPeerRescueRequest({
    required String uid,
    required String text,
    required String category,
  }) async {
    if (CrisisDetectionService.containsCrisisLanguage(text)) {
      throw const CrisisContentBlockedException();
    }
    final requestRef = _peerRescueRequestsCol.doc();
    final batch = _db.batch();
    batch.set(requestRef, {
      'text': text,
      'category': category,
      'status': PeerRescueStatus.open.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_peerRescueIdentityMapCol.doc(requestRef.id), {
      'contentId': requestRef.id,
      'contentType': 'request',
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_sub(uid, 'peerRescuePosts').doc(requestRef.id), {
      'contentType': 'request',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// Throws [CrisisContentBlockedException] instead of writing if [text]
  /// trips the shared crisis-language check. Writes the public (uid-free)
  /// reply and its identity-map entry in a single atomic batch.
  Future<void> createPeerRescueReply({
    required String requestId,
    required String uid,
    required String text,
  }) async {
    if (CrisisDetectionService.containsCrisisLanguage(text)) {
      throw const CrisisContentBlockedException();
    }
    final replyRef = _peerRescueRepliesCol(requestId).doc();
    final batch = _db.batch();
    batch.set(replyRef, {
      'text': text,
      'helpfulCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_peerRescueIdentityMapCol.doc(replyRef.id), {
      'contentId': replyRef.id,
      'contentType': 'reply',
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  // Ownership is no longer checked client-side (the public document carries
  // no uid to check). The Firestore rule for this update instead performs a
  // get() on peer_rescue_identity_map/{requestId} and compares its uid to
  // request.auth.uid — see firestore.rules. A non-owner's update attempt is
  // rejected by the rule, not by this method.
  Future<void> resolvePeerRescueRequest(String requestId) =>
      _peerRescueRequestsCol.doc(requestId).update({
        'status': PeerRescueStatus.resolved.name,
      });

  /// Whether [uid] is the (locally-recorded) author of peer-rescue request
  /// [requestId] — read from the caller's own private
  /// users/{uid}/peerRescuePosts marker, not from the public request
  /// document (which never carries a uid). Purely a UI hint for showing the
  /// "Mark Resolved" action; the real enforcement is the Firestore rule.
  Stream<bool> isMyPeerRescueRequestStream(String uid, String requestId) =>
      _sub(uid, 'peerRescuePosts')
          .doc(requestId)
          .snapshots()
          .map((d) => d.exists);

  // No per-user vote tracking in Phase 1 — a plain counter, so a student
  // could tap "Helpful" more than once. Acceptable for a first version;
  // flagged as a known limitation rather than adding uid-array tracking now.
  Future<void> markPeerRescueReplyHelpful(String requestId, String replyId) =>
      _peerRescueRepliesCol(requestId).doc(replyId).update({
        'helpfulCount': FieldValue.increment(1),
      });

  // ─── Peer Rescue Reports (write-only moderation queue) ────────────────────
  // Same pattern as contactMessages: captured for manual Firestore Console
  // review, no admin read/UI exists yet to act on them in-app.

  Future<void> reportPeerRescueContent({
    required String reportedContentId,
    required String reportedContentType,
    required String reportedByUid,
  }) => _db.collection('peer_rescue_reports').add({
    'reportedContentId': reportedContentId,
    'reportedContentType': reportedContentType,
    'reportedByUid': reportedByUid,
    'createdAt': FieldValue.serverTimestamp(),
  });

  // ─── Intelligence Report ──────────────────────────────────────────────────

  Stream<IntelligenceReport?> intelligenceReportStream(String uid) =>
      _sub(uid, 'reports')
          .doc('intelligence')
          .snapshots()
          .map(
            (snap) => snap.exists && snap.data() != null
                ? IntelligenceReport.fromMap(snap.data()!)
                : null,
          );

  Future<void> saveIntelligenceReport(String uid, IntelligenceReport r) =>
      _sub(uid, 'reports').doc('intelligence').set(r.toMap());

  // ─── Simulator Goals ─────────────────────────────────────────────────────

  Stream<List<SimulatorGoal>> simulatorGoalsStream(String uid) =>
      _sub(uid, 'simulatorGoals')
          .orderBy('savedAtMs', descending: true)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => SimulatorGoal.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<DocumentReference> addGoal(String uid, SimulatorGoal goal) =>
      _sub(uid, 'simulatorGoals').add(goal.toMap());

  Future<void> toggleGoal(String uid, String goalId, bool completed) =>
      _sub(uid, 'simulatorGoals').doc(goalId).update({'completed': completed});

  Future<void> deleteGoal(String uid, String goalId) =>
      _sub(uid, 'simulatorGoals').doc(goalId).delete();

  // ─── Achievement Score ───────────────────────────────────────────────────
  // Stored as a single document users/{uid}/achievementScore/current.
  // Replaced on every recalculation — no history needed.

  Future<void> saveAchievementScore(String uid, Map<String, dynamic> data) =>
      _sub(uid, 'achievementScore').doc('current').set(data);

  // ─── University Match ─────────────────────────────────────────────────────
  // Single document — replaced on every refresh.

  Stream<UniversityMatchReport?> universityMatchStream(String uid) =>
      _sub(uid, 'universityMatch')
          .doc('current')
          .snapshots()
          .map(
            (snap) => snap.exists && snap.data() != null
                ? UniversityMatchReport.fromMap(snap.id, snap.data()!)
                : null,
          );

  Future<void> saveUniversityMatch(String uid, UniversityMatchReport r) =>
      _sub(uid, 'universityMatch').doc('current').set(r.toMap());

  // ─── Shield Analyses ─────────────────────────────────────────────────────

  Stream<List<ShieldAnalysis>> shieldAnalysesStream(String uid) =>
      _sub(uid, 'shieldAnalyses')
          .orderBy('timestampMs', descending: true)
          .limit(20)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => ShieldAnalysis.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> saveShieldAnalysis(String uid, ShieldAnalysis a) =>
      _sub(uid, 'shieldAnalyses').add(a.toMap());

  // ─── Coach Sessions ───────────────────────────────────────────────────────

  Stream<List<CoachSession>> coachSessionsStream(String uid) =>
      _sub(uid, 'coachSessions')
          .orderBy('ts', descending: true)
          .limit(20)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => CoachSession.fromMap(d.id, d.data()))
                .toList(),
          );

  /// Generates a fresh document id for a coach session without writing
  /// anything yet, so the id is known immediately at submission time
  /// (before the model finishes streaming) rather than only after
  /// [saveCoachSession] resolves. This lets the just-answered Quick check
  /// card tag its XP award to a session id right away instead of racing
  /// the save.
  String newCoachSessionId(String uid) => _sub(uid, 'coachSessions').doc().id;

  /// Saves the session's text content.
  ///
  /// RACE PROOF: the session id is generated up front (see
  /// [newCoachSessionId]) so a student can answer the Quick check before
  /// this save has resolved, racing [recordQuizAnswer] /
  /// [markCoachSessionQuestionXpAwarded] over the network in either order.
  /// `xpAwardedIndexes` and `quizAnswers` are deliberately stripped from
  /// the written map here, and the write uses `merge: true`, so this call
  /// can only ever touch the text fields it actually lists:
  ///   - If this save lands first, it creates the doc without those two
  ///     fields; a later quiz-answer/XP write merges them in untouched.
  ///   - If a quiz-answer/XP write lands first instead (creating the doc
  ///     itself via its own merge), this save arriving after never
  ///     overwrites or clears those fields, because they are absent from
  ///     this write's map and `merge: true` only ever touches fields that
  ///     are present.
  /// Without both the field-stripping and `merge: true`, a plain `.set()`
  /// here would replace the whole document and silently wipe out any
  /// quiz answer or XP award that had already landed.
  Future<void> saveCoachSession(String uid, String id, CoachSession s) {
    final data = s.toMap()
      ..remove('xpAwardedIndexes')
      ..remove('quizAnswers');
    return _sub(
      uid,
      'coachSessions',
    ).doc(id).set(data, SetOptions(merge: true));
  }

  Future<void> deleteCoachSession(String uid, String id) =>
      _sub(uid, 'coachSessions').doc(id).delete();

  /// Persists one Quick check question's chosen answer (0-based question
  /// index -> chosen choice index) so the one-attempt rule survives a
  /// reload or a history tile being collapsed and reopened — without this,
  /// only the award state was persisted, so a student could answer wrong,
  /// reload, and answer again. A merging, dotted-field-path write: Firestore
  /// deep-merges map fields under `merge: true`, so this only ever adds or
  /// overwrites this one question's entry, never the whole `quizAnswers`
  /// map, and creates the document if [saveCoachSession] hasn't landed yet.
  Future<void> recordQuizAnswer(
    String uid,
    String id,
    int questionIndex,
    int chosenIndex,
  ) => _sub(uid, 'coachSessions').doc(id).set({
    'quizAnswers': {questionIndex.toString(): chosenIndex},
  }, SetOptions(merge: true));

  /// Marks one Quick check question (by its 0-based index) as having had
  /// its XP awarded, ever, so it is never awarded again on a rebuild or a
  /// later history reopen. A merging `arrayUnion` so this never fails even
  /// if it somehow races ahead of the session's own initial save, and
  /// naturally de-duplicates if called twice for the same index.
  Future<void> markCoachSessionQuestionXpAwarded(
    String uid,
    String id,
    int questionIndex,
  ) => _sub(uid, 'coachSessions').doc(id).set({
    'xpAwardedIndexes': FieldValue.arrayUnion([questionIndex]),
  }, SetOptions(merge: true));

  // ─── Syndicates (top-level collection) ───────────────────────────────────────
  // Syndicates live at /syndicates/{id}, not under /users/, so any member
  // can read or update them according to Firestore security rules.

  CollectionReference<Map<String, dynamic>> get _syndicatesCol =>
      _db.collection('syndicates');

  /// Streams all syndicates ordered by creation time (newest first).
  /// Client-side split into "mine" and "discover" because Firestore has no
  /// arrayNotContains operator.
  Stream<List<Syndicate>> syndicatesStream() => _syndicatesCol
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (s) => s.docs.map((d) => Syndicate.fromMap(d.id, d.data())).toList(),
      );

  Future<void> createSyndicate(Syndicate s) => _syndicatesCol.add(s.toMap());

  Future<void> joinSyndicate(String uid, String syndicateId) =>
      _syndicatesCol.doc(syndicateId).update({
        'memberUids': FieldValue.arrayUnion([uid]),
      });

  Future<void> leaveSyndicate(String uid, String syndicateId) =>
      _syndicatesCol.doc(syndicateId).update({
        'memberUids': FieldValue.arrayRemove([uid]),
      });

  // ─── My Scholarships ─────────────────────────────────────────────────────────

  static String _scholDocId(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

  Stream<List<MyScholarship>> myScholarshipsStream(String uid) =>
      _sub(uid, 'myScholarships')
          .orderBy('deadlineMs')
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => MyScholarship.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> saveMyScholarship(String uid, MyScholarship s) =>
      _sub(uid, 'myScholarships').doc(_scholDocId(s.name)).set(s.toMap());

  Future<void> removeMyScholarship(String uid, String name) =>
      _sub(uid, 'myScholarships').doc(_scholDocId(name)).delete();

  // ─── University Applications ──────────────────────────────────────────────

  Stream<List<UniversityApplication>> universityApplicationsStream(
    String uid,
  ) => _sub(uid, 'universityApplications')
      .orderBy('deadlineMs')
      .snapshots()
      .map(
        (s) => s.docs
            .map((d) => UniversityApplication.fromMap(d.id, d.data()))
            .toList(),
      );

  Future<DocumentReference> addUniversityApplication(
    String uid,
    UniversityApplication a,
  ) => _sub(uid, 'universityApplications').add(a.toMap());

  Future<void> updateUniversityApplication(
    String uid,
    UniversityApplication a,
  ) => _sub(uid, 'universityApplications').doc(a.id).update(a.toMap());

  Future<void> deleteUniversityApplication(String uid, String id) =>
      _sub(uid, 'universityApplications').doc(id).delete();

  // ─── Portfolio Views ──────────────────────────────────────────────────────

  Future<void> recordPortfolioView(String uid) =>
      _sub(uid, 'portfolioViews').add({
        'timestamp': FieldValue.serverTimestamp(),
        'viewerLocation': null,
        'duration': null,
        'sessionId': _randomSessionId(),
      });

  Stream<List<PortfolioView>> portfolioViewsStream(String uid) =>
      _sub(uid, 'portfolioViews')
          .orderBy('timestamp', descending: true)
          .limit(100)
          .snapshots()
          .map(
            (s) => s.docs.map((d) {
              final data = Map<String, dynamic>.from(d.data());
              final ts = data['timestamp'];
              if (ts is Timestamp)
                data['timestampMs'] = ts.millisecondsSinceEpoch;
              return PortfolioView.fromMap(d.id, data);
            }).toList(),
          );

  static String _randomSessionId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random();
    return List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  // ─── Premium Waitlist ────────────────────────────────────────────────────

  Future<void> joinPremiumWaitlist({
    required String? uid,
    required String email,
    required String featureName,
  }) => _db.collection('premiumWaitlist').add({
    'uid': uid,
    'email': email,
    'featureName': featureName,
    'timestamp': FieldValue.serverTimestamp(),
  });

  // ─── Interest Registrations (public, no auth required) ───────────────────

  Future<void> registerInterest({
    required String name,
    required String email,
    required String role,
  }) => _db.collection('interestRegistrations').add({
    'name': name,
    'email': email,
    'role': role,
    'timestamp': FieldValue.serverTimestamp(),
  });

  // ─── Contact Messages (public, no auth required) ──────────────────────────

  Future<void> submitContactMessage({
    required String name,
    required String email,
    required String message,
  }) => _db.collection('contactMessages').add({
    'name': name,
    'email': email,
    'message': message,
    'submittedAt': FieldValue.serverTimestamp(),
  });

  // ─── Gamification ─────────────────────────────────────────────────────────
  // Streak/XP/badge fields live on the same users/{uid} profile document,
  // written via merge/increment/arrayUnion so they never race with a
  // full-profile saveProfile() write from onboarding or Settings.

  Future<void> recordDailyActivity(
    String uid, {
    required int newStreak,
    required DateTime activeDate,
  }) => _userDoc(uid).set({
    'currentStreak': newStreak,
    'lastActiveDate': activeDate.millisecondsSinceEpoch,
  }, SetOptions(merge: true));

  Future<void> addXp(String uid, int amount) => _userDoc(
    uid,
  ).set({'totalXp': FieldValue.increment(amount)}, SetOptions(merge: true));

  Future<void> awardBadges(String uid, List<String> badgeIds) =>
      _userDoc(uid).set({
        'earnedBadges': FieldValue.arrayUnion(badgeIds),
      }, SetOptions(merge: true));

  Future<void> setLastCelebratedStreakMilestone(String uid, int milestone) =>
      _userDoc(uid).set({
        'lastCelebratedStreakMilestone': milestone,
      }, SetOptions(merge: true));

  Future<void> setLastCelebratedLevel(String uid, int level) => _userDoc(
    uid,
  ).set({'lastCelebratedLevel': level}, SetOptions(merge: true));

  // ─── Theme preference ────────────────────────────────────────────────────
  // Lives on the same users/{uid} profile document, written via merge so it
  // never races with a full-profile saveProfile() write from onboarding or
  // Settings — same pattern as the gamification fields above.

  Future<void> setThemeMode(String uid, String mode) =>
      _userDoc(uid).set({'themeMode': mode}, SetOptions(merge: true));

  // ─── Mascot & guided tour preferences ────────────────────────────────────
  // Same merge-write pattern as themeMode above.

  Future<void> setHasSeenTour(String uid, bool value) =>
      _userDoc(uid).set({'hasSeenTour': value}, SetOptions(merge: true));

  Future<void> setShowMascot(String uid, bool value) =>
      _userDoc(uid).set({'showMascot': value}, SetOptions(merge: true));

  // ─── SAT Math Center progress ───────────────────────────────────────────
  // users/{uid}/satProgress/{lessonId}, one document per lesson. Already
  // covered by the generic owner-only subcollection rule in
  // firestore.rules (the `match /{collection}/{docId}` block under
  // `users/{userId}`, which allows read/write for any collection except
  // `usage`) — no rule change needed.

  Stream<List<SatProgress>> satProgressStream(String uid) =>
      _sub(uid, 'satProgress').snapshots().map(
        (s) => s.docs.map((d) => SatProgress.fromJson(d.id, d.data())).toList(),
      );

  /// Records one attempt at [lessonId] (scoring [score] out of [total]),
  /// updating attempts/bestScore/lastScore, and awards
  /// [Gamification.xpPerLesson] XP the first time only (see
  /// computeSatAttemptDecision). Wrapped in a transaction, same pattern as
  /// incrementUsage above, so two quick submissions for the same lesson
  /// cannot both read "not yet awarded" and both grant XP. The addXp call
  /// itself happens after the transaction commits (addXp is a separate
  /// merge/increment write, not part of this transaction), but the
  /// transaction is what decides, exactly once, whether that call happens
  /// at all — so a caller can trust the returned bool even though the two
  /// writes are not atomic with each other.
  ///
  /// Returns whether XP was actually awarded on this call, so the caller
  /// can show a "+20 XP" line only when it's true.
  Future<bool> recordSatAttempt(
    String uid,
    String lessonId, {
    required int score,
    required int total,
  }) async {
    final ref = _sub(uid, 'satProgress').doc(lessonId);
    var shouldAwardXp = false;
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      final decision = computeSatAttemptDecision(
        previousAttempts: data?['attempts'] as int? ?? 0,
        previousBestScore: data?['bestScore'] as int? ?? 0,
        previousXpAwarded: data?['xpAwarded'] as bool? ?? false,
        score: score,
        total: total,
      );
      shouldAwardXp = decision.shouldAwardXp;
      tx.set(ref, {
        'completed': decision.completed,
        'bestScore': decision.bestScore,
        'lastScore': decision.lastScore,
        'totalQuestions': total,
        'attempts': decision.attempts,
        'xpAwarded': decision.xpAwarded,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    });
    if (shouldAwardXp) {
      await addXp(uid, Gamification.xpPerLesson);
    }
    return shouldAwardXp;
  }

  // ─── Error helper ─────────────────────────────────────────────────────────

  static void logError(String op, Object e) =>
      debugPrint('[FirestoreService] $op failed: $e');
}

/// Thrown by [FirestoreService.claimLeaderboardName] when the requested
/// name is already claimed by a different uid.
class LeaderboardNameTakenException implements Exception {
  @override
  String toString() => 'LeaderboardNameTakenException';
}

/// Thrown internally within [FirestoreService.claimMemberIdIfNeeded] when a
/// randomly generated candidate ID is already claimed, so the caller retries
/// with a new candidate. Never escapes that method.
class MemberIdTakenException implements Exception {
  @override
  String toString() => 'MemberIdTakenException';
}

/// Thrown by [FirestoreService.incrementUsage] when firestore.rules refuses
/// the write because the caller has already used their free monthly limit
/// for that feature and is not on a paid plan.
class UsageLimitReachedException implements Exception {
  @override
  String toString() => 'UsageLimitReachedException';
}
