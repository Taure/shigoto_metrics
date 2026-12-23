-module(eqwalizer_specs).
-moduledoc """
Specs eqWAlizer uses in place of a dependency's own. prometheus 6.1.2 declares
`prometheus_histogram:value/2` as returning `{number(), ...}` but returns the
per-bucket counts as a list.
""".
-export(['prometheus_histogram:value'/2]).

-spec 'prometheus_histogram:value'(
    prometheus_metric:name(), prometheus_metric:label_values()
) -> {[non_neg_integer()], infinity | number()} | undefined.
'prometheus_histogram:value'(_, _) -> error(eqwalizer_specs).
