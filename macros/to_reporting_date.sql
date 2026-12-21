{# Convert a UTC timestamp to the business's reporting date (vars.reporting_timezone). #}
{% macro to_reporting_date(ts_utc) -%}
    cast(timezone('{{ var("reporting_timezone") }}', cast({{ ts_utc }} as timestamp) at time zone 'UTC') as date)
{%- endmacro %}
