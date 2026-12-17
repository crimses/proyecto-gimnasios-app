import { Hono } from "hono";
import type { Env } from "./types";
import { resolverGym, type Gym } from "./gym";
import { PaginaInicio } from "./pages/home";
import { PaginaNoEncontrada } from "./pages/not-found";

type Variables = { gym: Gym };

const app = new Hono<{ Bindings: Env; Variables: Variables }>();

app.use("*", async (c, next) => {
  const hostname = new URL(c.req.url).hostname;
  const gym = await resolverGym(hostname, c.env);
  if (!gym) {
    return c.html(<PaginaNoEncontrada />, 404);
  }
  c.set("gym", gym);
  await next();
});

app.get("/", (c) => {
  return c.html(<PaginaInicio gym={c.get("gym")} />);
});

app.get("/manifest.webmanifest", (c) => {
  const gym = c.get("gym");
  const iconos = gym.logo_url
    ? [
        { src: gym.logo_url, sizes: "192x192", type: "image/png" },
        { src: gym.logo_url, sizes: "512x512", type: "image/png" },
      ]
    : [];

  return c.json({
    name: `Socios de ${gym.nombre}`,
    short_name: gym.nombre,
    start_url: "/",
    display: "standalone",
    theme_color: gym.color_primario,
    background_color: gym.color_primario,
    icons: iconos,
  });
});

// Cualquier otra ruta (JS, CSS, imágenes de la app de React) la sirve el binding de assets.
app.get("*", (c) => c.env.ASSETS.fetch(c.req.raw));

export default app;
