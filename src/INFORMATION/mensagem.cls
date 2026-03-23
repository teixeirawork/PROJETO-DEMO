Class INFORMATION.mensagem Extends Ens.Request
{

Property nome As %String;

Storage Default
{
<Data name="mensagemDefaultData">
<Subscript>"mensagem"</Subscript>
<Value name="1">
<Value>nome</Value>
</Value>
</Data>
<DefaultData>mensagemDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
