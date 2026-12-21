.PHONY: all load build docs clean
all: load build docs
load:
	python load_raw.py
build:
	dbt build --profiles-dir .
docs:
	dbt docs generate --profiles-dir . --static
clean:
	rm -rf target dbt_packages logs warehouse.duckdb
