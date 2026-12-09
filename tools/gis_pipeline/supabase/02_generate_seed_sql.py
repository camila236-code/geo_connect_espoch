import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(__file__))
OUT_DIR = os.path.join(BASE_DIR, "out")
SUPA_DIR = os.path.join(BASE_DIR, "supabase")

def esc(val):
    if val is None:
        return "NULL"
    return "'" + str(val).replace("'", "''") + "'"


def main():
    with open(os.path.join(OUT_DIR, "campus_buildings.geojson"), encoding="utf-8") as f:
        buildings = json.load(f)["features"]
    with open(os.path.join(OUT_DIR, "fie_aulas_all.geojson"), encoding="utf-8") as f:
        spaces = json.load(f)["features"]

    lines = [
        "-- Seed automático generado desde campus_buildings.geojson y fie_aulas_all.geojson",
        "begin;",
        "insert into public.faculties (id, name, short_name, center_geom) values",
        "  ('fie', 'Facultad de Informática y Electrónica', 'FIE', st_setsrid(st_makepoint(-78.6762, -1.6555), 4326))",
        "on conflict (id) do update set name = excluded.name;",
        "",
    ]

    for ft in buildings:
        p = ft["properties"]
        geom_json = json.dumps(ft["geometry"], ensure_ascii=False)
        faculty_id = "'fie'" if p.get("is_fie") else "NULL"
        lines.append(
            f"insert into public.buildings (id, faculty_id, imr_code, name, is_fie, area_m2, height_m, base_height_m, geom) values ("
            f"{esc(p['id'])}, {faculty_id}, {esc(p.get('imr_code'))}, {esc(p['name'])}, "
            f"{'true' if p.get('is_fie') else 'false'}, {p.get('area_m2', 0)}, {p.get('height_m', 7.0)}, {p.get('base_height_m', 0.0)}, "
            f"st_setsrid(st_geomfromgeojson({esc(geom_json)}), 4326)) "
            f"on conflict (id) do update set name = excluded.name, geom = excluded.geom, height_m = excluded.height_m;"
        )

    lines.append("")
    lines.append("insert into public.floors (id, building_id, level_index, label) values")
    lines.append("  ('bldg_120_f0', 'bldg_120', 0, 'PB'),")
    lines.append("  ('bldg_120_f1', 'bldg_120', 1, 'P1'),")
    lines.append("  ('bldg_120_f2', 'bldg_120', 2, 'P2')")
    lines.append("on conflict (id) do nothing;")
    lines.append("")

    for ft in spaces:
        p = ft["properties"]
        geom_json = json.dumps(ft["geometry"], ensure_ascii=False)
        lines.append(
            f"insert into public.spaces (id, building_id, floor_level, floor_label, imr_code, name, category, height_m, base_height_m, geom) values ("
            f"{esc(p['id'])}, {esc(p['building_id'])}, {p['floor']}, {esc(p['floor_label'])}, {esc(p.get('imr_code'))}, "
            f"{esc(p['name'])}, {esc(p['category'])}, {p['height_m']}, {p['base_height_m']}, "
            f"st_setsrid(st_geomfromgeojson({esc(geom_json)}), 4326)) "
            f"on conflict (id) do update set name = excluded.name, category = excluded.category, geom = excluded.geom;"
        )

    lines.append("commit;")
    out_sql = os.path.join(SUPA_DIR, "02_seed_data.sql")
    with open(out_sql, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"Generated {out_sql}: {len(buildings)} buildings + {len(spaces)} spaces")


if __name__ == "__main__":
    main()
