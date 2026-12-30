proc scale {value {factor 2}} {
    return [expr {$value * $factor}]
}
set inputValue 10
