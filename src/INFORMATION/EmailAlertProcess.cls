/// "Processo de teste para validar o disparo de alertas via EnsLib.EMail.AlertOperation através de erro forçado.
Class INFORMATION.EmailAlertProcess Extends Ens.BusinessProcessBPL
{

Storage Default
{
<Type>%Storage.Persistent</Type>
}

/// BPL Definition
XData BPL [ XMLNamespace = "http://www.intersystems.com/bpl" ]
{
<process language='objectscript' request='INFORMATION.mensagem' response='Ens.Response' height='2000' width='2000' >
<sequence xend='200' yend='450' >
<code name='TriggerError' xpos='200' ypos='250' >
<![CDATA[ set div = 10 / 1]]>
</code>
<alert value='request.nome' xpos='200' ypos='350' />
</sequence>
</process>
}

}
