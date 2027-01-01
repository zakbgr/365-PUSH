// Writes src/config.blood from .env. Only the public URL and anon key belong there.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
const env = existsSync('.env') ? readFileSync('.env', 'utf8') : '';
const get = k => JSON.stringify(env.match(new RegExp(`^${k}=(.*)$`, 'm'))?.[1].trim() ?? '');
writeFileSync('src/config.blood', `namespace app\n\nconst URL: str = ${get('EXPO_PUBLIC_SUPABASE_URL')}\nconst KEY: str = ${get('EXPO_PUBLIC_SUPABASE_ANON_KEY')}\n`);
