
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
proc toJson(data: DataTable): JsonNode =
  result = newJObject()

  for engine in Engines:
    var engineNode = newJObject()

    if data.hasKey(engine):
      for key, infos in data[engine]:
        var infosNode = newJArray()

        for info in infos:
          infosNode.add(%info)

        engineNode[key] = infosNode

    result[$engine] = engineNode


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
  writeFile(json_path, pretty(toJson(data)))


# ファイルから復元
proc loadData(path: string): DataTable =
  try:
    return fromJson(parseFile(path))
  except:
    result = initDataTable()
    return result

var data_table* = loadData(json_path)
saveData(data_table)