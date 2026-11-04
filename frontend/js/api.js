/* Minimal API client */
const Api = (() => {
  async function request(path, { method = "GET", body, token, headers = {}, rawBody = false } = {}) {
    const cfg = window.STEM_CONFIG || {};
    const base = (cfg.apiUrl || "").replace(/\/$/, "");
    if (!base) {
      throw new Error("API URL not configured. Set STEM_CONFIG.apiUrl after deploy.");
    }
    const h = { ...headers };
    if (body !== undefined && !(body instanceof FormData) && !h["Content-Type"] && !rawBody) {
      h["Content-Type"] = "application/json";
    }
    if (token) h.Authorization = `Bearer ${token}`;

    let payload;
    if (body === undefined) {
      payload = undefined;
    } else if (rawBody || typeof body === "string") {
      payload = body;
    } else {
      payload = JSON.stringify(body);
    }

    const res = await fetch(`${base}${path}`, {
      method,
      headers: h,
      body: payload,
    });

    const text = await res.text();
    let data = null;
    try {
      data = text ? JSON.parse(text) : null;
    } catch {
      data = { raw: text };
    }

    if (!res.ok) {
      const detail =
        (data && (data.error || data.message)) ||
        (data && data.raw && String(data.raw).slice(0, 200)) ||
        res.statusText ||
        "";
      const msg = detail
        ? `HTTP ${res.status}: ${detail}`
        : `HTTP ${res.status}: Request failed`;
      const err = new Error(msg);
      err.status = res.status;
      err.data = data;
      throw err;
    }
    return data;
  }

  return {
    health: () => request("/health"),
    /**
     * Learner profile. notices=false (default) skips expensive content_notices.
     * Pass { notices: true } for Home banner / account content updates.
     */
    me: (token, opts = {}) => {
      const notices = Boolean(opts && opts.notices);
      return request(`/me?notices=${notices ? "1" : "0"}`, { token });
    },
    updateMe: (token, body) =>
      request("/me", { method: "PATCH", body, token }),
    /** Top learners by XP (Rank, Name, XP, Grade). Default/max 100. */
    leaderboard: (token, opts = {}) => {
      const limit = opts && opts.limit != null ? Number(opts.limit) : 100;
      const q = Number.isFinite(limit) ? `?limit=${Math.max(1, Math.min(limit, 100))}` : "";
      return request(`/leaderboard${q}`, { token });
    },
    /** Home carousel: curated list, else top visited (or random) lessons. */
    recommendations: (token) => request("/recommendations", { token }),
    /** Study Science / Technology / Engineering carousel. Same JSON as Home. */
    categoryRecommendations: (token, category) => {
      const slug = String(category || "")
        .trim()
        .toLowerCase();
      return request(`/recommendations/${encodeURIComponent(slug)}`, { token });
    },
    /** Honor-system: claim Facebook Follow → 6 months free subscription. */
    claimFacebookFollow: (token, body) =>
      request("/me/facebook/follow", { method: "POST", body, token }),
    /** Honor-system: FB comment/feedback every 3 months keeps ads suppressed. */
    claimFacebookEngagement: (token, body) =>
      request("/me/facebook/engagement", { method: "POST", body, token }),
    /** Public school catalog (token optional — public GET /schools). */
    listSchools: (token) => request("/schools", token ? { token } : {}),
    /** Admin catalog including pending learner requests. */
    listSchoolsAdmin: (token) => request("/schools/admin", { token }),
    /** Public: request a school not yet in the catalog (sign-up). */
    requestSchool: (body) =>
      request("/schools/requests", { method: "POST", body }),
    createSchool: (token, body) =>
      request("/schools", { method: "POST", body, token }),
    updateSchool: (token, schoolId, body) =>
      request(`/schools/${encodeURIComponent(schoolId)}`, {
        method: "PUT",
        body,
        token,
      }),
    approveSchool: (token, schoolId) =>
      request(`/schools/${encodeURIComponent(schoolId)}/approve`, {
        method: "POST",
        token,
      }),
    deleteSchool: (token, schoolId) =>
      request(`/schools/${encodeURIComponent(schoolId)}`, {
        method: "DELETE",
        token,
      }),
    listTasks: (token) => request("/tasks", { token }),
    createTask: (token, body) => request("/tasks", { method: "POST", body, token }),
    updateTask: (token, id, body) => request(`/tasks/${id}`, { method: "PUT", body, token }),
    deleteTask: (token, id) => request(`/tasks/${id}`, { method: "DELETE", token }),
    /** Published mastery collections (personal + admin-shared). */
    listMastery: (token) => request("/mastery", { token }),
    createMastery: (token, body) =>
      request("/mastery", { method: "POST", body, token }),
    getMastery: (token, masteryId) =>
      request(`/mastery/${encodeURIComponent(masteryId)}`, { token }),
    updateMastery: (token, masteryId, body) =>
      request(`/mastery/${encodeURIComponent(masteryId)}`, {
        method: "PUT",
        body,
        token,
      }),
    deleteMastery: (token, masteryId) =>
      request(`/mastery/${encodeURIComponent(masteryId)}`, {
        method: "DELETE",
        token,
      }),
    listSubjects: (token) => request("/subjects", { token }),
    listLevels: (token, subjectId) => request(`/subjects/${subjectId}/levels`, { token }),
    listQuestions: (token, subjectId, levelId, includeAnswers = false) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions` +
          (includeAnswers ? "?include_answers=true" : ""),
        { token }
      ),
    createSubject: (token, body) => request("/subjects", { method: "POST", body, token }),
    listScienceTopics: (token) => request("/science/topics", { token }),
    getScienceTopic: (token, subjectId) =>
      request(`/science/topics/${encodeURIComponent(subjectId)}`, { token }),
    startScienceTopic: (token, body) =>
      request("/science/topics", { method: "POST", body, token }),
    completeScienceTopic: (token, subjectId) =>
      request(`/science/topics/${encodeURIComponent(subjectId)}/complete`, {
        method: "POST",
        token,
      }),
    listTechnologyTopics: (token) => request("/technology/topics", { token }),
    getTechnologyTopic: (token, subjectId) =>
      request(`/technology/topics/${encodeURIComponent(subjectId)}`, { token }),
    startTechnologyTopic: (token, body) =>
      request("/technology/topics", { method: "POST", body, token }),
    completeTechnologyTopic: (token, subjectId) =>
      request(`/technology/topics/${encodeURIComponent(subjectId)}/complete`, {
        method: "POST",
        token,
      }),
    recordTopicAccess: (token, body) =>
      request("/study/access", { method: "POST", body, token }),
    topicUsage: (token, subjectId) =>
      request(`/admin/topics/${encodeURIComponent(subjectId)}/usage`, { token }),
    updateSubject: (token, subjectId, body) =>
      request(`/subjects/${encodeURIComponent(subjectId)}`, {
        method: "PUT",
        body,
        token,
      }),
    createLevel: (token, subjectId, body) =>
      request(`/subjects/${encodeURIComponent(subjectId)}/levels`, {
        method: "POST",
        body,
        token,
      }),
    updateLevel: (token, subjectId, levelId, body) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}`,
        { method: "PUT", body, token }
      ),
    deleteLevel: (token, subjectId, levelId) => {
      if (!subjectId || !levelId) {
        return Promise.reject(new Error("subjectId and levelId are required to delete a level"));
      }
      return request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}`,
        { method: "DELETE", token }
      );
    },
    uploadQuestionsCsv: (token, subjectId, levelId, csvText, replace = false) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions` +
          (replace ? "?replace=true" : ""),
        {
          method: "POST",
          body: csvText,
          token,
          rawBody: true,
          headers: { "Content-Type": "text/csv" },
        }
      ),
    uploadQuestionsDocx: (token, subjectId, levelId, docxBase64, replace = false) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions` +
          (replace ? "?replace=true" : ""),
        {
          method: "POST",
          body: { docx_base64: docxBase64 },
          token,
        }
      ),
    clearQuestions: (token, subjectId, levelId) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions`,
        { method: "DELETE", token }
      ),
    updateQuestion: (token, subjectId, levelId, questionId, body) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions/${encodeURIComponent(questionId)}`,
        { method: "PUT", body, token }
      ),
    deleteQuestion: (token, subjectId, levelId, questionId) =>
      request(
        `/subjects/${encodeURIComponent(subjectId)}/levels/${encodeURIComponent(levelId)}/questions/${encodeURIComponent(questionId)}`,
        { method: "DELETE", token }
      ),
    adminSeed: (token) => request("/admin/seed", { method: "POST", token }),
    startSession: (token, body) => request("/study/sessions", { method: "POST", body, token }),
    submitAnswer: (token, sessionId, body) =>
      request(`/study/sessions/${sessionId}/answers`, { method: "POST", body, token }),
    completeSession: (token, sessionId, body) =>
      request(`/study/sessions/${sessionId}/complete`, { method: "POST", body, token }),
    /** Placement assessment: preview question counts per level */
    previewAssessment: (token, subjectId) =>
      request(
        `/study/assessment/preview?subject_id=${encodeURIComponent(subjectId)}`,
        { token }
      ),
    /** Start assessment (10 balanced questions × each level) */
    startAssessment: (token, body) =>
      request("/study/assessment", { method: "POST", body, token }),
    completeAssessment: (token, assessmentId, body) =>
      request(`/study/assessment/${encodeURIComponent(assessmentId)}/complete`, {
        method: "POST",
        body,
        token,
      }),
    getProgress: (token, subjectId) =>
      request(
        `/study/progress${subjectId ? `?subject_id=${encodeURIComponent(subjectId)}` : ""}`,
        { token }
      ),
    /**
     * Lightweight Study page payload: levels + progress for subject_id, plus
     * progress_rows for the full base topic (radar). Prefer over /insights.
     */
    studyLanding: (token, subjectId) =>
      request(
        `/study/landing?subject_id=${encodeURIComponent(subjectId)}`,
        { token }
      ),
    /**
     * One round-trip for Study open: { subjects, landing }.
     * subjectId optional — server defaults when omitted.
     */
    studyBootstrap: (token, subjectId) =>
      request(
        `/study/bootstrap${
          subjectId ? `?subject_id=${encodeURIComponent(subjectId)}` : ""
        }`,
        { token }
      ),
    /**
     * Insights dashboard. notices=false (default) skips expensive content_notices.
     * Prefer ProfileCache / ensureContentNotices for the Home-style banner.
     */
    insights: (token, opts = {}) => {
      const notices = Boolean(opts && opts.notices);
      const sid = opts && opts.subjectId;
      const q = new URLSearchParams();
      q.set("notices", notices ? "1" : "0");
      if (sid) q.set("subject_id", sid);
      return request(`/insights?${q.toString()}`, { token });
    },
    submitPayment: (token, body) => request("/payments", { method: "POST", body, token }),
    listPayments: (token) => request("/payments", { token }),
  };
})();
