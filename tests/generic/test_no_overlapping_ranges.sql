{# Model-level test: cost validity ranges for the same SKU must not overlap. #}
{% test no_overlapping_ranges(model) %}
select a.sku
from {{ model }} a
join {{ model }} b
  on a.sku = b.sku and a.valid_from < b.valid_from and a.valid_to >= b.valid_from
{% endtest %}
