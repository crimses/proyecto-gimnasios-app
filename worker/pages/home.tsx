import type { Gym } from "../gym";
import { colorDeTextoContrastante } from "../color";

export function PaginaInicio({ gym }: { gym: Gym }) {
  const textoPrimario = colorDeTextoContrastante(gym.color_primario);

  return (
    <html lang="es">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>{gym.nombre}</title>
        <link rel="manifest" href="/manifest.webmanifest" />
        <style>{`
          :root { --gym-primario: ${gym.color_primario}; --gym-acento: ${gym.color_acento}; }
          body {
            margin: 0;
            font-family: system-ui, -apple-system, sans-serif;
            background: var(--gym-primario);
            color: ${textoPrimario};
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
          }
          .tarjeta { text-align: center; padding: 2rem; }
          .tarjeta img { max-width: 160px; margin-bottom: 1.5rem; }
          h1 { font-size: 1.5rem; margin: 0 0 .5rem; }
          p { opacity: .85; margin: 0; }
        `}</style>
      </head>
      <body>
        <div class="tarjeta">
          {gym.logo_url ? <img src={gym.logo_url} alt={gym.nombre} /> : null}
          <h1>Socios de {gym.nombre}</h1>
          <p>Escaneá el QR de tu máquina para empezar.</p>
        </div>
      </body>
    </html>
  );
}
