
[cmdletbinding()]


param(
    
    [Parameter(ValueFromPipeLine=$True)]
    [string]
    $ScriptName

)


Clear-Content -Path $ScriptName -Stream 'Zone.Identifier'

