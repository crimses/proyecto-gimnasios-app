import { describe, expect, it } from "vitest";
import { obtenerSubdominio } from "./gym";

describe("obtenerSubdominio", () => {
  const DOMINIO = "misala.app";

  it("devuelve el primer segmento cuando el host termina en .DOMINIO", () => {
    expect(obtenerSubdominio("fuerzamoreno.misala.app", DOMINIO)).toBe("fuerzamoreno");
    expect(obtenerSubdominio("titanfit.misala.app", DOMINIO)).toBe("titanfit");
  });

  it("devuelve null cuando el host es exactamente el DOMINIO (sin subdominio)", () => {
    expect(obtenerSubdominio("misala.app", DOMINIO)).toBeNull();
  });

  it("devuelve null cuando el host no pertenece al DOMINIO", () => {
    expect(obtenerSubdominio("otrositio.com", DOMINIO)).toBeNull();
  });

  it("usa el primer segmento cuando hay subdominios anidados", () => {
    expect(obtenerSubdominio("a.b.misala.app", DOMINIO)).toBe("a");
  });
});
