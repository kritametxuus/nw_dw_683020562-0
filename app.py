from pathlib import Path

import duckdb
import streamlit as st

st.markdown(
    "# Hello world: This is my first streamlit app: "
    ":blue[Mr.Kritamet Mekakat ID 683020562-0]"
)

db_path = Path(__file__).resolve().with_name("northwind_dw.duckdb")
con = duckdb.connect(str(db_path), read_only=True)
try:
    tables = con.execute(
        """
        select table_schema as schema,
            table_name as "table",
            table_type as type
        from information_schema.tables
        where table_schema in ('raw', 'staging', 'warehouse')
        order by table_schema, table_name
        """
    ).df()

    row_counts = []
    col_counts = []

    for schema, table in zip(tables["schema"], tables["table"]):
        escaped_schema = schema.replace('"', '""')
        escaped_table = table.replace('"', '""')
        n_rows = con.execute(
            f'SELECT COUNT(*) AS n FROM "{escaped_schema}"."{escaped_table}"'
        ).fetchone()[0]
        row_counts.append(n_rows)

        n_cols = con.execute(
            """
            select count(*) as c
            from information_schema.columns
            where table_schema = ?
              and table_name = ?
            """,
            [schema, table],
        ).fetchone()[0]
        col_counts.append(n_cols)
finally:
    con.close()

tables["rows"] = row_counts
tables["columns"] = col_counts
st.dataframe(tables, hide_index=True)

st.subheader("ตารางในคลังข้อมูล")
cols = st.columns(3)
for idx, schema in enumerate(["raw", "staging", "warehouse"]):
    count = (tables["schema"] == schema).sum()
    cols[idx].metric(label=schema, value=f"{count} ตาราง")
