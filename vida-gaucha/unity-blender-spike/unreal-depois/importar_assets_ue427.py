# -*- coding: utf-8 -*-
"""
Vida Gaucha - spike: importar FBX na Unreal Engine 4.27 e montar rua de amostra.
ESQUELETO NAO TESTADO na Unreal (feito a partir da API Python oficial da 4.27).
Validar/ajustar na primeira abertura no PC.

Como usar:
  1. Abra um projeto UE 4.27 qualquer (template Blank serve).
  2. Ajuste FBX_DIR abaixo para a pasta blender/exports deste pacote.
  3. No editor: Window > Developer Tools > Output Log, troque o modo para
     Python e rode:  exec(open(r"CAMINHO/importar_assets_ue427.py").read())
     (ou File > Execute Python Script, se disponivel no seu build.)
"""
import os
import unreal

# >>> AJUSTE AQUI: pasta com os .fbx exportados do Blender <<<
FBX_DIR = r"C:\VidaGaucha\blender\exports"
DEST = "/Game/VidaGaucha/Spike"

PERSONAGENS = ["charles", "rafaela"]          # skeletal mesh + animacoes
CENARIO = ["casa_charles", "casa_popular_a", "casa_popular_b", "casa_popular_c",
           "comercio_padaria", "comercio_mercadinho", "comercio_farmacia",
           "carro_hatch", "arvore", "poste"]  # static mesh


def importar(nome, skeletal):
    """Importa um FBX com as opcoes certas p/ personagem ou cenario."""
    caminho = os.path.join(FBX_DIR, nome + ".fbx")
    if not os.path.exists(caminho):
        unreal.log_warning("FBX nao encontrado: " + caminho)
        return None
    tarefa = unreal.AssetImportTask()
    tarefa.filename = caminho
    tarefa.destination_path = DEST
    tarefa.automated = True
    tarefa.replace_existing = True
    tarefa.save = True
    opcoes = unreal.FbxImportUI()
    opcoes.import_mesh = True
    opcoes.import_textures = True
    opcoes.import_materials = True
    opcoes.import_as_skeletal = skeletal
    opcoes.import_animations = skeletal       # Idle/Walk/Run/Jump/Crouch
    if skeletal:
        # Esqueleto novo a partir do FBX (nomes de bones ja vem limpos).
        opcoes.skeletal_mesh_import_data.set_editor_property(
            "import_uniform_scale", 1.0)      # ja esta em metros
    else:
        # Sem combinar: mantem pecas separadas (ex.: portas do carro).
        opcoes.static_mesh_import_data.set_editor_property(
            "combine_meshes", False)
        opcoes.static_mesh_import_data.set_editor_property(
            "import_uniform_scale", 1.0)
    tarefa.options = opcoes
    unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks([tarefa])
    unreal.log("Importado: " + nome)
    return tarefa


def colocar(nome, x_cm, y_cm, yaw_graus=0.0):
    """Posiciona um asset importado no level atual (Unreal usa centimetros)."""
    asset = unreal.load_asset(DEST + "/" + nome)
    if asset is None:
        unreal.log_warning("Asset nao carregou: " + nome)
        return
    ator = unreal.EditorLevelLibrary.spawn_actor_from_object(
        asset, unreal.Vector(x_cm, y_cm, 0.0),
        unreal.Rotator(0.0, yaw_graus, 0.0))
    if ator:
        ator.set_actor_label(nome)


def main():
    for nome in PERSONAGENS:
        importar(nome, skeletal=True)
    for nome in CENARIO:
        importar(nome, skeletal=False)
    # Rua de amostra (posicoes em cm; ajuste ao seu gosto no editor):
    colocar("casa_charles", 0, 0)
    colocar("casa_popular_a", 1200, 0)
    colocar("casa_popular_b", 2400, 0)
    colocar("comercio_padaria", 0, 1800, 180)
    colocar("comercio_mercadinho", 1400, 1800, 180)
    colocar("comercio_farmacia", 2800, 1800, 180)
    colocar("carro_hatch", 600, 900, 90)
    colocar("arvore", -600, 600)
    colocar("poste", 1800, 600)
    colocar("charles", 300, 700)
    colocar("rafaela", 450, 700)
    unreal.log("Vida Gaucha spike: importacao concluida (validar visualmente).")


if __name__ == "__main__":
    main()
