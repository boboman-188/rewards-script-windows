import { existsSync } from 'node:fs'
import { openSessionDb, closeSessionDb } from './scripts/lib/commandUtils.js'

const dbPath = 'sessions/sessions.db'
let sessions = []
if (existsSync(dbPath)) {
    const db = openSessionDb(dbPath, { readonly: true })
    try {
        sessions = db.prepare(
            "SELECT email, platform FROM sessions WHERE json_array_length(storage_state, '$.cookies') > 0 AND json_type(fingerprint) = 'object'"
        ).all()
    } finally {
        closeSessionDb(db)
    }
}
console.log(JSON.stringify(sessions))
