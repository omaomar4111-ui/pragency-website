// functions/api/admin/tasks.js
// Collection endpoint for Agency Tasks (GET list, POST create)

function jsonOk(data, status = 200) {
  return new Response(JSON.stringify({ success: true, ...data }), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' }
  });
}

function jsonErr(message, status = 400) {
  return new Response(JSON.stringify({ success: false, error: message }), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' }
  });
}

export async function onRequestGet(context) {
  const { request, env } = context;
  const db = env.DB || env.ANALYTICS_DB;
  if (!db) return jsonErr('Database not available', 500);

  const url = new URL(request.url);
  const projectId = url.searchParams.get('project_id');
  const assignedTo = url.searchParams.get('assigned_to');

  try {
    let query = 'SELECT * FROM tasks';
    const params = [];
    const conditions = [];

    if (projectId) {
      conditions.push('project_id = ?');
      params.push(projectId);
    }
    if (assignedTo) {
      conditions.push('assigned_to = ?');
      params.push(assignedTo);
    }
    if (conditions.length > 0) {
      query += ' WHERE ' + conditions.join(' AND ');
    }
    query += ' ORDER BY created_at DESC LIMIT 100';

    const stmt = params.length ? db.prepare(query).bind(...params) : db.prepare(query);
    const { results } = await stmt.all();
    return jsonOk({ tasks: results || [] });
  } catch (err) {
    return jsonErr(err.message, 500);
  }
}

export async function onRequestPost(context) {
  const { request, env } = context;
  const db = env.DB || env.ANALYTICS_DB;
  if (!db) return jsonErr('Database not available', 500);

  try {
    const body = await request.json().catch(() => ({}));
    const title = (body.title || '').trim();
    if (!title) return jsonErr('Task title is required', 400);

    const id = 'task_' + Date.now().toString(36) + '_' + Math.random().toString(36).slice(2, 6);
    const now = new Date().toISOString();

    await db.prepare(`
      INSERT INTO tasks (id, project_id, title, description, assigned_to, priority, status, due_date, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).bind(
      id,
      body.project_id || null,
      title,
      body.description || '',
      body.assigned_to || null,
      body.priority || 'medium',
      body.status || 'todo',
      body.due_date || null,
      now,
      now
    ).run();

    return jsonOk({ id, title, status: body.status || 'todo' }, 201);
  } catch (err) {
    return jsonErr(err.message, 500);
  }
}
