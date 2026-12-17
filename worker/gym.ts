import { createSupabaseClient } from "./supabase";
import type { Env } from "./types";

export interface Gym {
  id: number;
  nombre: string;
  subdominio: string;
  dominio_propio: string | null;
  logo_url: string | null;
  color_primario: string;
  color_acento: string;
  whatsapp: string | null;
  activo: boolean;
}

const TTL_MS = 60_000;
const cache = new Map<string, { gym: Gym | null; expiraEn: number }>();

/**
 * Si `hostname` termina en `.${dominio}`, devuelve el primer segmento
 * (el subdominio). Si `hostname` es exactamente `dominio`, o no coincide
 * con el dominio de la plataforma (dominio propio, Fase 3), devuelve null.
 */
export function obtenerSubdominio(hostname: string, dominio: string): string | null {
  if (hostname === dominio) return null;
  const sufijo = `.${dominio}`;
  if (!hostname.endsWith(sufijo)) return null;
  const prefijo = hostname.slice(0, hostname.length - sufijo.length);
  const primerSegmento = prefijo.split(".")[0];
  return primerSegmento || null;
}

export async function resolverGym(hostname: string, env: Env): Promise<Gym | null> {
  const subdominio = obtenerSubdominio(hostname, env.DOMINIO);
  if (!subdominio) return null;

  const ahora = Date.now();
  const cacheado = cache.get(subdominio);
  if (cacheado && cacheado.expiraEn > ahora) return cacheado.gym;

  const supabase = createSupabaseClient(env);
  const { data } = await supabase
    .from("gyms")
    .select("*")
    .eq("subdominio", subdominio)
    .eq("activo", true)
    .maybeSingle();

  const gym = (data as Gym | null) ?? null;
  cache.set(subdominio, { gym, expiraEn: ahora + TTL_MS });
  return gym;
}
