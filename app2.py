from pathlib import Path

import duckdb
import streamlit as st

st.markdown(
    "# Hello world: This is my first streamlit app: "
    ":blue[Mr.Kritamet Mekakat ID 683020562-0]"
)

st.subheader("ตารางในคลังข้อมูล แบ่งตามชั้นข้อมูล")

database_path = Path(__file__).resolve().parent / "northwind_dw.duckdb"
if not database_path.exists():
    st.error("ไม่พบไฟล์ฐานข้อมูล northwind_dw.duckdb")
    st.stop()

try:
    connection = duckdb.connect(str(database_path), read_only=True)
    try:
        tables = connection.execute(
            """
            SELECT
                CASE
                    WHEN table_schema = 'raw' THEN 'raw'
                    WHEN table_schema = 'staging'
                      OR regexp_matches(table_schema, '(^|_)staging$') THEN 'staging'
                    WHEN table_schema = 'warehouse'
                      OR regexp_matches(table_schema, '(^|_)warehouse$') THEN 'warehouse'
                END AS layer,
                table_schema,
                table_name
            FROM information_schema.tables
            WHERE table_type IN ('BASE TABLE', 'VIEW')
              AND table_schema NOT IN ('information_schema', 'pg_catalog')
              AND (
                    table_schema = 'raw'
                    OR regexp_matches(table_schema, '(^|_)staging$')
                    OR regexp_matches(table_schema, '(^|_)warehouse$')
              )
            ORDER BY layer, table_name
            """
        ).fetchdf()
        row_counts = []
        for table_schema, table_name in zip(
            tables["table_schema"], tables["table_name"]
        ):
            escaped_schema = table_schema.replace('"', '""')
            escaped_table = table_name.replace('"', '""')
            row_counts.append(
                connection.execute(
                    f'SELECT COUNT(*) FROM "{escaped_schema}"."{escaped_table}"'
                ).fetchone()[0]
            )
        tables["row_count"] = row_counts
    finally:
        connection.close()
except duckdb.Error as error:
    st.error(f"อ่านรายชื่อตารางจากฐานข้อมูลไม่สำเร็จ: {error}")
    st.stop()

layer_columns = st.columns(3)
for column, layer in zip(layer_columns, ("raw", "staging", "warehouse")):
    layer_tables = tables.loc[tables["layer"] == layer, ["table_name", "row_count"]]
    layer_tables = layer_tables.rename(columns={"row_count": "จำนวนข้อมูล (แถว)"})
    with column:
        st.metric(f"{layer} — จำนวนตาราง", len(layer_tables))
        if layer_tables.empty:
            st.caption("ยังไม่มีตาราง")
        else:
            st.dataframe(layer_tables, hide_index=True, width="stretch")