Class BS.OrderService Extends Ens.BusinessService
{

Parameter ADAPTER = "EnsLib.HTTP.InboundAdapter";

/// Processamento de entrada utilizando tipos modernos do IRIS 2025.1
Method OnProcessInput(pRequest As %Stream.Object, Output pResponse As Ens.Response) As %Status
{
    Set startTime = $ZH
    // adicionanod comentario para atualizar diferença
    Try
    {
        // Validação de escopo com parênteses obrigatórios e funções em UPPERCASE
        If ( ( $ISOBJECT(pRequest) = 0 ) || ( pRequest.Size = 0 ) )
        {
            $$$ThrowStatus($$$ERROR($$$GeneralError, "Payload is empty or invalid."))
        }

        $$$TRACE("Starting BS process: " _ pRequest.Size _ " bytes received.")

        // Lógica de negócio e chamada para BP aqui
        // Set status = ..SendRequestSync("BrIdger.Demo.BP.OrderProcess", pRequest, .pResponse)
        
        Set pResponse = ##class(Ens.StringResponse).%New()
        Set pResponse.StringValue = "Processed successfully in " _ ( $ZH - startTime ) _ "s"
        
        // Atribuição de status apenas ao final do sucesso para evitar ocultar erros anteriores
        Set status = $$$OK
    }
    Catch exception
    {
        // Uso de nome completo 'exception' e tratamento sem sobrescrever status prematuramente
        Set status = exception.AsStatus()
        
        $$$LOGERROR("Error in BS Layer [OrderService]: " _ exception.DisplayString())
        
        // Alerta crítico seguindo o padrão de nomenclatura camelCase para instâncias
        Set alertRequest = ##class(Ens.AlertRequest).%New($LB("Critical Error in BS", status))
        Do ..SendAlert(alertRequest)
    }
    
    Return status
}

}
