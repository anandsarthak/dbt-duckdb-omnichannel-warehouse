"""EL step: land raw CSV exports in DuckDB exactly as delivered (all text), one schema per source system.

In production these tables would be written by Fivetran/Airbyte or the Shopify & Amazon SP-API connectors;
this script plays that role locally so the dbt project runs end to end.
"""
import duckdb, pathlib, sys

DB = sys.argv[1] if len(sys.argv) > 1 else "warehouse.duckdb"
RAW = pathlib.Path(__file__).parent / "raw_data"
SOURCES = {
    "raw_shopify": ["shopify_orders", "shopify_order_lines", "shopify_refunds"],
    "raw_amazon": ["amazon_orders", "amazon_fees"],
    "raw_gsheets": ["gsheet_product_catalog", "gsheet_unit_costs"],
    "raw_shipstation": ["shipstation_shipments"],
}

con = duckdb.connect(DB)
con.execute("SET TimeZone = 'UTC'")
for schema, tables in SOURCES.items():
    con.execute(f"CREATE SCHEMA IF NOT EXISTS {schema}")
    for t in tables:
        name = t.split("_", 1)[1] if schema != "raw_gsheets" else t.replace("gsheet_", "")
        con.execute(f"""
            CREATE OR REPLACE TABLE {schema}.{name} AS
            SELECT *, current_timestamp AS _loaded_at
            FROM read_csv('{RAW / (t + '.csv')}', all_varchar = true, header = true)
        """)
        n = con.execute(f"SELECT count(*) FROM {schema}.{name}").fetchone()[0]
        print(f"loaded {schema}.{name:<18} {n:>7,} rows")
con.close()
