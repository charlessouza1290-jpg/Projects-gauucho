using UnityEngine;

/// <summary>
/// Setor 1 do spike: Rua Esperança (Barnabé) com leve curva cruzando
/// uma quadra da Av. Dorival. Tudo procedural/autoral, semente fixa.
/// Layout em metros: Esperança corre no eixo Z (x = 6*sin(z/55)),
/// Dorival corre no eixo X em z = 0. Spawn em frente à casa do Charles.
/// </summary>
public static class WorldBuilder
{
    // Paleta limpa/estilizada (inspiração de direção de arte apenas;
    // nenhum asset de outro jogo é usado ou copiado).
    static readonly Color Grass   = new Color(0.34f, 0.52f, 0.28f);
    static readonly Color Asphalt = new Color(0.23f, 0.23f, 0.25f);
    static readonly Color Sidewalk= new Color(0.72f, 0.70f, 0.66f);
    static readonly Color Curb    = new Color(0.55f, 0.54f, 0.50f);
    static readonly Color LineW   = new Color(0.92f, 0.92f, 0.88f);
    static readonly Color LineY   = new Color(0.95f, 0.78f, 0.25f);
    static readonly Color Tile    = new Color(0.62f, 0.30f, 0.20f);
    static readonly Color Tile2   = new Color(0.52f, 0.26f, 0.18f);
    static readonly Color Wood    = new Color(0.55f, 0.38f, 0.24f);
    static readonly Color WoodDk  = new Color(0.42f, 0.28f, 0.17f);
    static readonly Color Glass   = new Color(0.16f, 0.28f, 0.38f);
    static readonly Color Metal   = new Color(0.35f, 0.37f, 0.40f);
    static readonly Color Trunk   = new Color(0.40f, 0.28f, 0.18f);

    static readonly Color[] HouseColors =
    {
        new Color(0.93f, 0.85f, 0.68f), new Color(0.80f, 0.88f, 0.90f),
        new Color(0.94f, 0.76f, 0.70f), new Color(0.78f, 0.88f, 0.74f),
        new Color(0.96f, 0.90f, 0.80f), new Color(0.85f, 0.78f, 0.92f),
        new Color(0.92f, 0.82f, 0.58f), new Color(0.74f, 0.84f, 0.86f),
    };

    public static float EsperancaX(float z) => 6f * Mathf.Sin(z / 55f);
    static float EsperancaYaw(float z) => Mathf.Atan(6f / 55f * Mathf.Cos(z / 55f)) * Mathf.Rad2Deg;

    public static Vector3 SpawnPoint => new Vector3(EsperancaX(-26f) + 4.6f, 0.15f, -26f); // calçada

    public static GameObject Build()
    {
        var root = new GameObject("Setor1_RuaEsperanca_x_Dorival");
        var rng = new System.Random(20261222);

        Ground(root.transform);
        Esperanca(root.transform);
        Dorival(root.transform);
        HousesAlongEsperanca(root.transform, rng);
        CommerceAlongDorival(root.transform, rng);
        BusStop(root.transform, new Vector3(EsperancaX(-14f) + 5.2f, 0f, -14f), -90f);
        ParkedCar(root.transform, new Vector3(EsperancaX(-33f) + 2.4f, 0f, -33f), EsperancaYaw(-33f));
        ParkedCar(root.transform, new Vector3(-24f, 0f, 4.6f), 90f, new Color(0.75f, 0.22f, 0.20f));

        // Funde a geometria estática por material (draw calls caem muito).
        // Personagens ficam fora deste root e não entram no batch.
        StaticBatchingUtility.Combine(root);
        return root;
    }

    static void Ground(Transform root)
    {
        var g = GameObject.CreatePrimitive(PrimitiveType.Plane);
        g.name = "Chao";
        g.transform.SetParent(root, false);
        g.transform.localScale = new Vector3(19f, 1f, 19f); // 190 x 190 m
        g.GetComponent<MeshRenderer>().sharedMaterial = Prim.Mat(Grass, 0.05f);

        // Relevo leve: morros achatados longe das vias (cenário, sem colisor).
        var hills = new[]
        {
            new Vector3(-78f, -3.2f, -62f), new Vector3(82f, -4.0f, -48f),
            new Vector3(-84f, -3.6f, 58f),  new Vector3(78f, -3.0f, 66f),
            new Vector3(0f, -5.0f, -95f),   new Vector3(-30f, -4.4f, 92f),
        };
        foreach (var h in hills)
            Prim.Sphere(root, "Morro", h, new Vector3(64f, 13f, 48f),
                new Color(0.38f, 0.58f, 0.32f), smoothness: 0.05f);
    }

    static void Esperanca(Transform root)
    {
        // Rua curva em segmentos de 5 m, largura 7 m.
        for (float z = -72.5f; z < 72.5f; z += 5f)
        {
            float zm = z + 2.5f;
            float x = EsperancaX(zm);
            float yaw = EsperancaYaw(zm);
            var seg = new GameObject("EsperancaSeg");
            seg.transform.SetParent(root, false);
            seg.transform.localPosition = new Vector3(x, 0f, zm);
            seg.transform.localEulerAngles = new Vector3(0f, yaw, 0f);

            Prim.Box(seg.transform, "Asfalto", new Vector3(0f, 0.02f, 0f),
                new Vector3(7f, 0.04f, 5.15f), Asphalt);
            // Faixa central tracejada
            if (Mathf.Abs(zm) > 8f)
                Prim.Box(seg.transform, "Faixa", new Vector3(0f, 0.045f, 0f),
                    new Vector3(0.16f, 0.01f, 2.2f), LineY);
            foreach (float side in new[] { -1f, 1f })
            {
                Prim.Box(seg.transform, "Calcada", new Vector3(side * 4.45f, 0.06f, 0f),
                    new Vector3(1.9f, 0.12f, 5.15f), Sidewalk, collider: true);
                Prim.Box(seg.transform, "MeioFio", new Vector3(side * 3.55f, 0.05f, 0f),
                    new Vector3(0.18f, 0.14f, 5.15f), Curb);
            }
        }
        // Faixa de pedestres no cruzamento com a Dorival
        for (int i = -3; i <= 3; i++)
            Prim.Box(root, "Zebra", new Vector3(EsperancaX(-8.6f) + i * 0.95f, 0.05f, -8.6f),
                new Vector3(0.55f, 0.01f, 2.6f), LineW);
    }

    static void Dorival(Transform root)
    {
        // Avenida reta no eixo X, largura 12 m + canteiro central.
        Prim.Box(root, "DorivalAsfalto", new Vector3(0f, 0.015f, 0f),
            new Vector3(150f, 0.03f, 12f), Asphalt);
        Prim.Box(root, "Canteiro", new Vector3(0f, 0.09f, 0f),
            new Vector3(150f, 0.18f, 1.4f), Grass, collider: true);
        foreach (float side in new[] { -1f, 1f })
        {
            Prim.Box(root, "DorivalCalcada", new Vector3(0f, 0.06f, side * 7.1f),
                new Vector3(150f, 0.12f, 2.2f), Sidewalk, collider: true);
            Prim.Box(root, "DorivalFaixa", new Vector3(0f, 0.035f, side * 3f),
                new Vector3(150f, 0.01f, 0.15f), LineW);
        }
        for (float x = -66f; x <= 66f; x += 12f)
        {
            if (Mathf.Abs(x) < 9f) continue; // cruzamento livre
            Tree(root, new Vector3(x, 0.15f, 0f), 0.85f);
            StreetLight(root, new Vector3(x + 6f, 0f, -6.6f), 0f);
            StreetLight(root, new Vector3(x + 6f, 0f, 6.6f), 180f);
        }
    }

    static void HousesAlongEsperanca(Transform root, System.Random rng)
    {
        int idx = 0;
        for (float z = -62f; z <= 62f; z += 12.5f)
        {
            foreach (float side in new[] { -1f, 1f })
            {
                if (Mathf.Abs(z) < 13f) continue;              // esquina da Dorival
                if (side > 0 && Mathf.Abs(z + 25f) < 6f) continue; // casa do Charles
                float x = EsperancaX(z) + side * 11.5f;
                float yaw = side > 0 ? -90f : 90f;             // frente para a rua
                House(root, new Vector3(x, 0f, z + (float)(rng.NextDouble() * 2 - 1)),
                    yaw, HouseColors[idx++ % HouseColors.Length], rng);
            }
            // Postes com fios acompanhando a rua (lado leste)
            float px = EsperancaX(z) + 5.6f;
            Pole(root, new Vector3(px, 0f, z));
            if (z < 62f)
            {
                float pz2 = z + 12.5f;
                Vector3 a = new Vector3(px, 6.9f, z);
                Vector3 b = new Vector3(EsperancaX(pz2) + 5.6f, 6.9f, pz2);
                Prim.Wire(root, "Fio", a, b);
                Prim.Wire(root, "Fio", a + Vector3.up * -0.45f, b + Vector3.up * -0.45f);
            }
            if (Mathf.Abs(z) > 14f)
                Tree(root, new Vector3(EsperancaX(z) - 5.7f, 0.1f, z + 4f),
                    0.9f + (float)rng.NextDouble() * 0.35f);
        }
        CharlesHouse(root);
    }

    /// <summary>Casa popular brasileira: muro+portão, telha, caixa d'água, grade.</summary>
    static void House(Transform root, Vector3 pos, float yaw, Color wall, System.Random rng)
    {
        var h = new GameObject("Casa");
        h.transform.SetParent(root, false);
        h.transform.localPosition = pos;
        h.transform.localEulerAngles = new Vector3(0f, yaw, 0f);
        // Convenção local: frente da casa = +Z local.
        float w = 7.5f + (float)rng.NextDouble() * 1.5f;
        float d = 7f;
        float wallH = 3.1f;

        Prim.Box(h.transform, "Corpo", new Vector3(0f, wallH / 2f, 0f),
            new Vector3(w, wallH, d), wall, collider: true);
        Prim.Roof(h.transform, "Telhado", new Vector3(0f, wallH, 0f),
            w + 0.9f, d + 0.9f, 1.7f, rng.NextDouble() < 0.5 ? Tile : Tile2);
        // Caixa d'água
        Prim.Cylinder(h.transform, "CaixaDagua", new Vector3(w * 0.28f, wallH + 1.15f, -d * 0.18f),
            0.55f, 0.85f, new Color(0.25f, 0.45f, 0.75f));
        // Porta + janelas com grade
        Prim.Box(h.transform, "Porta", new Vector3(-w * 0.22f, 1.05f, d / 2f + 0.03f),
            new Vector3(0.95f, 2.1f, 0.08f), WoodDk);
        foreach (float wx in new[] { w * 0.24f, -w * 0.38f })
        {
            Prim.Box(h.transform, "Janela", new Vector3(wx, 1.75f, d / 2f + 0.03f),
                new Vector3(1.25f, 1.15f, 0.07f), Glass, smoothness: 0.6f);
            for (int b = -1; b <= 1; b++)
                Prim.Box(h.transform, "Grade", new Vector3(wx + b * 0.4f, 1.75f, d / 2f + 0.09f),
                    new Vector3(0.035f, 1.15f, 0.035f), Metal);
        }
        // Muro frontal com vão do portão + portão de grade
        float fenceZ = d / 2f + 2.6f;
        foreach (float s in new[] { -1f, 1f })
            Prim.Box(h.transform, "Muro", new Vector3(s * (w / 4f + 0.85f), 0.75f, fenceZ),
                new Vector3(w / 2f - 1.7f, 1.5f, 0.18f), wall, collider: true);
        for (int b = 0; b < 6; b++)
            Prim.Box(h.transform, "Portao", new Vector3(-1.35f + b * 0.54f, 0.8f, fenceZ),
                new Vector3(0.05f, 1.6f, 0.05f), Metal);
        Prim.Box(h.transform, "PortaoTopo", new Vector3(0f, 1.58f, fenceZ),
            new Vector3(3.1f, 0.06f, 0.06f), Metal);
        // Quintalzinho de grama entre muro e casa
        Prim.Box(h.transform, "Quintal", new Vector3(0f, 0.03f, d / 2f + 1.3f),
            new Vector3(w, 0.06f, 2.6f), Grass);
    }

    /// <summary>Casa do Charles: térreo de alvenaria + andar superior de madeira com sacada.</summary>
    static void CharlesHouse(Transform root)
    {
        float z = -26f;
        var h = new GameObject("CasaDoCharles");
        h.transform.SetParent(root, false);
        h.transform.localPosition = new Vector3(EsperancaX(z) + 11.5f, 0f, z);
        h.transform.localEulerAngles = new Vector3(0f, -90f, 0f); // frente (+Z local) p/ rua

        Prim.Box(h.transform, "Terreo", new Vector3(0f, 1.55f, 0f),
            new Vector3(8f, 3.1f, 7f), new Color(0.94f, 0.88f, 0.76f), collider: true);
        // Andar superior de madeira (tábuas horizontais)
        Prim.Box(h.transform, "AndarMadeira", new Vector3(0f, 4.45f, -0.3f),
            new Vector3(7.6f, 2.7f, 6.4f), Wood, collider: true);
        for (int i = 0; i < 5; i++)
            Prim.Box(h.transform, "Tabua", new Vector3(0f, 3.35f + i * 0.55f, 2.92f),
                new Vector3(7.62f, 0.07f, 0.04f), WoodDk);
        Prim.Roof(h.transform, "Telhado", new Vector3(0f, 5.8f, -0.3f),
            8.6f, 7.6f, 1.8f, Tile);
        // Sacada com guarda-corpo
        Prim.Box(h.transform, "SacadaPiso", new Vector3(0f, 3.18f, 3.6f),
            new Vector3(5.4f, 0.16f, 1.5f), WoodDk, collider: true);
        for (int b = 0; b < 11; b++)
            Prim.Box(h.transform, "SacadaGrade", new Vector3(-2.5f + b * 0.5f, 3.75f, 4.28f),
                new Vector3(0.05f, 1.0f, 0.05f), WoodDk);
        Prim.Box(h.transform, "SacadaTopo", new Vector3(0f, 4.26f, 4.28f),
            new Vector3(5.4f, 0.07f, 0.07f), WoodDk);
        // Porta, janelas, caixa d'água
        Prim.Box(h.transform, "Porta", new Vector3(-1.8f, 1.05f, 3.53f),
            new Vector3(1f, 2.1f, 0.08f), WoodDk);
        Prim.Box(h.transform, "JanelaTerreo", new Vector3(1.9f, 1.8f, 3.53f),
            new Vector3(1.6f, 1.2f, 0.07f), Glass, smoothness: 0.6f);
        Prim.Box(h.transform, "JanelaCima", new Vector3(-1.6f, 4.7f, 2.93f),
            new Vector3(1.3f, 1.2f, 0.07f), Glass, smoothness: 0.6f);
        Prim.Box(h.transform, "PortaSacada", new Vector3(1.5f, 4.35f, 2.93f),
            new Vector3(0.95f, 2.05f, 0.07f), WoodDk);
        Prim.Cylinder(h.transform, "CaixaDagua", new Vector3(2.6f, 6.3f, -1.8f),
            0.6f, 0.9f, new Color(0.25f, 0.45f, 0.75f));
        // Muro + portão
        foreach (float s in new[] { -1f, 1f })
            Prim.Box(h.transform, "Muro", new Vector3(s * 2.85f, 0.75f, 6.1f),
                new Vector3(2.3f, 1.5f, 0.18f), new Color(0.94f, 0.88f, 0.76f), collider: true);
        for (int b = 0; b < 6; b++)
            Prim.Box(h.transform, "Portao", new Vector3(-1.35f + b * 0.54f, 0.8f, 6.1f),
                new Vector3(0.05f, 1.6f, 0.05f), Metal);
    }

    static void CommerceAlongDorival(Transform root, System.Random rng)
    {
        // Comércio no lado norte da Dorival, frente para a avenida (-Z).
        Shop(root, new Vector3(-30f, 0f, 13.5f), "PADARIA DO BAIRRO",
            new Color(0.96f, 0.80f, 0.45f), new Color(0.75f, 0.35f, 0.15f));
        Shop(root, new Vector3(-17f, 0f, 13.5f), "MERCADINHO ESPERANÇA",
            new Color(0.65f, 0.85f, 0.70f), new Color(0.15f, 0.45f, 0.30f));
        Shop(root, new Vector3(18f, 0f, 13.5f), "FARMÁCIA POPULAR",
            new Color(0.92f, 0.94f, 0.96f), new Color(0.15f, 0.55f, 0.75f));
        Shop(root, new Vector3(31f, 0f, 13.5f), "LANCHERIA DO PONTO",
            new Color(0.95f, 0.70f, 0.60f), new Color(0.70f, 0.20f, 0.20f));
        // Casas do lado sul da avenida
        int idx = 3;
        for (float x = -44f; x <= 44f; x += 12.5f)
        {
            if (Mathf.Abs(x) < 12f) continue;
            House(root, new Vector3(x, 0f, -14.5f), 0f,
                HouseColors[idx++ % HouseColors.Length], rng);
        }
    }

    static void Shop(Transform root, Vector3 pos, string sign, Color wall, Color band)
    {
        var s = new GameObject("Comercio_" + sign);
        s.transform.SetParent(root, false);
        s.transform.localPosition = pos;
        // Frente = -Z (para a avenida). Placa virada para -Z: yaw 180.
        Prim.Box(s.transform, "Corpo", new Vector3(0f, 2f, 0f),
            new Vector3(11f, 4f, 8f), wall, collider: true);
        Prim.Box(s.transform, "Faixa", new Vector3(0f, 3.55f, -4.06f),
            new Vector3(11.2f, 1.1f, 0.12f), band);
        Prim.Sign(s.transform, "Placa", new Vector3(0f, 3.55f, -4.16f),
            sign, Color.white, 0.8f, 180f);
        Prim.Box(s.transform, "Vitrine", new Vector3(-2.6f, 1.35f, -4.04f),
            new Vector3(5.2f, 2.1f, 0.08f), Glass, smoothness: 0.7f);
        Prim.Box(s.transform, "PortaLoja", new Vector3(2.8f, 1.15f, -4.04f),
            new Vector3(1.6f, 2.3f, 0.08f), Glass, smoothness: 0.7f);
        Prim.Box(s.transform, "Toldo", new Vector3(0f, 2.75f, -4.9f),
            new Vector3(10.6f, 0.08f, 1.9f), band, euler: new Vector3(18f, 0f, 0f));
        Prim.Roof(s.transform, "Telhado", new Vector3(0f, 4f, 0f),
            11.8f, 8.8f, 1.5f, Tile2);
        Prim.Cylinder(s.transform, "CaixaDagua", new Vector3(3.8f, 5.0f, 1.5f),
            0.65f, 0.95f, new Color(0.25f, 0.45f, 0.75f));
    }

    static void Tree(Transform root, Vector3 pos, float scale)
    {
        var t = new GameObject("Arvore");
        t.transform.SetParent(root, false);
        t.transform.localPosition = pos;
        Prim.Cylinder(t.transform, "Tronco", new Vector3(0f, 1.1f * scale, 0f),
            0.16f * scale, 2.2f * scale, Trunk, collider: true);
        var greens = new[]
        {
            new Color(0.30f, 0.55f, 0.28f), new Color(0.36f, 0.62f, 0.30f),
            new Color(0.26f, 0.50f, 0.26f),
        };
        Prim.Sphere(t.transform, "Copa", new Vector3(0f, 3.1f * scale, 0f),
            new Vector3(2.6f, 2.4f, 2.6f) * scale, greens[0]);
        Prim.Sphere(t.transform, "Copa2", new Vector3(0.8f * scale, 2.5f * scale, 0.4f * scale),
            new Vector3(1.8f, 1.7f, 1.8f) * scale, greens[1]);
        Prim.Sphere(t.transform, "Copa3", new Vector3(-0.8f * scale, 2.6f * scale, -0.3f * scale),
            new Vector3(1.7f, 1.6f, 1.7f) * scale, greens[2]);
    }

    static void Pole(Transform root, Vector3 pos)
    {
        Prim.Cylinder(root, "Poste", pos + Vector3.up * 3.6f, 0.14f, 7.2f,
            new Color(0.45f, 0.42f, 0.40f), collider: true);
        Prim.Box(root, "Cruzeta", pos + Vector3.up * 6.9f,
            new Vector3(1.6f, 0.1f, 0.1f), WoodDk);
    }

    static void StreetLight(Transform root, Vector3 pos, float yaw)
    {
        var l = new GameObject("Luminaria");
        l.transform.SetParent(root, false);
        l.transform.localPosition = pos;
        l.transform.localEulerAngles = new Vector3(0f, yaw, 0f);
        Prim.Cylinder(l.transform, "PosteLuz", new Vector3(0f, 3f, 0f), 0.09f, 6f, Metal, collider: true);
        Prim.Box(l.transform, "Braco", new Vector3(0f, 5.95f, 0.85f),
            new Vector3(0.08f, 0.08f, 1.8f), Metal);
        Prim.Box(l.transform, "Lampada", new Vector3(0f, 5.88f, 1.7f),
            new Vector3(0.32f, 0.12f, 0.6f), new Color(1f, 0.92f, 0.70f));
    }

    static void BusStop(Transform root, Vector3 pos, float yaw)
    {
        var b = new GameObject("ParadaDeOnibus");
        b.transform.SetParent(root, false);
        b.transform.localPosition = pos;
        b.transform.localEulerAngles = new Vector3(0f, yaw, 0f);
        foreach (float s in new[] { -1.6f, 1.6f })
            Prim.Cylinder(b.transform, "Pilar", new Vector3(s, 1.25f, 0f), 0.06f, 2.5f, Metal, collider: true);
        Prim.Box(b.transform, "Cobertura", new Vector3(0f, 2.55f, 0f),
            new Vector3(3.9f, 0.1f, 1.5f), new Color(0.20f, 0.45f, 0.70f),
            euler: new Vector3(6f, 0f, 0f));
        Prim.Box(b.transform, "Banco", new Vector3(0f, 0.55f, -0.25f),
            new Vector3(3.2f, 0.09f, 0.45f), Wood, collider: true);
        Prim.Sign(b.transform, "PlacaParada", new Vector3(0f, 2.15f, 0.35f),
            "PARADA", Color.white, 0.5f, 0f);
    }

    static void ParkedCar(Transform root, Vector3 pos, float yaw,
        Color body = default)
    {
        if (body == default) body = new Color(0.30f, 0.45f, 0.70f);
        var car = new GameObject("CarroEstacionado");
        car.transform.SetParent(root, false);
        car.transform.localPosition = pos;
        car.transform.localEulerAngles = new Vector3(0f, yaw, 0f);
        // Corpo arredondado por cápsula achatada + cabine.
        var hull = Prim.Capsule(car.transform, "Carroceria", new Vector3(0f, 0.55f, 0f),
            0.5f, 4.1f, body, euler: new Vector3(90f, 0f, 0f), smoothness: 0.55f);
        hull.transform.localScale = new Vector3(1.70f, 2.05f, 0.60f);
        var cabin = Prim.Capsule(car.transform, "Cabine", new Vector3(0f, 1.02f, -0.15f),
            0.5f, 2.1f, Glass, euler: new Vector3(90f, 0f, 0f), smoothness: 0.7f);
        cabin.transform.localScale = new Vector3(1.42f, 1.0f, 0.52f);
        Prim.Box(car.transform, "ColisorCarro", new Vector3(0f, 0.65f, 0f),
            new Vector3(1.8f, 1.3f, 4.2f), body, collider: true)
            .GetComponent<MeshRenderer>().enabled = false;
        foreach (float sx in new[] { -0.82f, 0.82f })
        foreach (float sz in new[] { -1.35f, 1.35f })
        {
            Prim.Cylinder(car.transform, "Roda", new Vector3(sx, 0.34f, sz),
                0.34f, 0.24f, new Color(0.10f, 0.10f, 0.11f),
                euler: new Vector3(0f, 0f, 90f));
            Prim.Cylinder(car.transform, "Calota", new Vector3(sx * 1.02f, 0.34f, sz),
                0.17f, 0.26f, Metal, euler: new Vector3(0f, 0f, 90f));
        }
        foreach (float sx in new[] { -0.6f, 0.6f })
        {
            Prim.Sphere(car.transform, "Farol", new Vector3(sx, 0.62f, 2.02f),
                new Vector3(0.34f, 0.2f, 0.12f), new Color(1f, 0.95f, 0.75f), smoothness: 0.8f);
            Prim.Sphere(car.transform, "Lanterna", new Vector3(sx, 0.66f, -2.02f),
                new Vector3(0.34f, 0.18f, 0.12f), new Color(0.8f, 0.15f, 0.15f), smoothness: 0.8f);
        }
    }
}
