
import std/[json, tables, strutils]

type
  Engines* = enum
    LuaLaTeX, Texres, Retex

  CompileInfo* = object
    elapsed*: int
    source_path*: string
    pdf_path*: string

  DataTable* = Table[Engines, Table[string, seq[CompileInfo]]]

const json_path = "data.json"

proc initDataTable(): DataTable =
  for engine in Engines:
    result[engine] = initTable[string, seq[CompileInfo]]()

# JSONに変換
proc `%`*(dt: DataTable): JsonNode =
  result = newJObject()
  for engine, innerTable in dt.pairs:
    # 外側のキー (Engines) を $engine で文字列化し、
    # 内側の Table[string, seq[CompileInfo]] は標準の % に任せる
    result[$engine] = %innerTable


# JSONから復元
proc fromJson(node: JsonNode): DataTable =
  result = initDataTable()

  for engineName, engineNode in node.pairs:
    let engine = parseEnum[Engines](engineName)

    var innerTable = initTable[string, seq[CompileInfo]]()

    for key, infosNode in engineNode.pairs:
      var infos: seq[CompileInfo] = @[]

      for infoNode in infosNode:
        infos.add(to(infoNode, CompileInfo))

      innerTable[key] = infos

    result[engine] = innerTable


# ファイルに保存
proc saveData*(data: DataTable) =
  writeFile(json_path, pretty(%data))


# ファイルから復元
proc loadData(path: string): DataTable =
  try:
    return fromJson(parseFile(path))
  except:
    result = initDataTable()
    return result

var data_table* = initDataTable()#loadData(json_path)
saveData(data_table)