Class INFORMATION.GraphMail Extends Ens.BusinessOperation
{

Parameter ADAPTER = "Ens.OutboundAdapter";

/// Secret (VALOR) gerado no Azure.
Property ClientSecret As %String(MAXLEN = 500);

/// E-mail UPN da conta Office 365 (Ex: no-reply@empresa.com.br)
Property Remetente As %String(MAXLEN = 200) [ InitialExpression = "no-reply@grupobridger.com.br" ];

Parameter SETTINGS = "ClientSecret:Basic,Remetente:Basic";

Method OnMessage(pReq As Ens.AlertRequest, Output pResp As Ens.Response) As %Status
{
    Set tSC = $$$OK
    Set token = ""

    Try {
        Set tenant   = "7d91cf3d-c1db-4102-aebe-a67b8bbb6a9b"
        Set clientId = "ebb505f1-48e4-454b-a562-a1081756a32c"

        // --- 1. Obter Token via OAuth2 ---
        Set r = ##class(%Net.HttpRequest).%New()
        Set r.Server = "login.microsoftonline.com"
        Set r.Https = 1
        Set r.Port = 443
        Set r.SSLConfiguration = "OfficeSSL"
        Set r.ContentType = "application/x-www-form-urlencoded"

        Set body = "grant_type=client_credentials"
            _"&client_id="_clientId
            _"&client_secret="_##class(%CSP.Page).EscapeURL(..ClientSecret)
            _"&scope=https%3A%2F%2Fgraph.microsoft.com%2F.default"

        Set bodyStream = ##class(%Stream.TmpCharacter).%New()
        Do bodyStream.Write(body)
        Set r.EntityBody = bodyStream

        Set tSC = r.Post("/"_tenant_"/oauth2/v2.0/token")
        If $$$ISERR(tSC) {
            $$$LOGERROR("Erro HTTP ao buscar token: "_$System.Status.GetErrorText(tSC))
            Quit
        }

        // Lê resposta completa do stream
        Set responseStr = ""
        While 'r.HttpResponse.Data.AtEnd {
            Set responseStr = responseStr _ r.HttpResponse.Data.Read(32000)
        }

        $$$LOGINFO("Resposta Azure: "_$Extract(responseStr,1,200))

        // Extrai access_token manualmente (evita bug do IRIS com underscore em JSON)
        Set tokenStart = $Find(responseStr, """access_token"":""")
        Set tokenEnd = $Find(responseStr, """", tokenStart)
        Set token = $Extract(responseStr, tokenStart, tokenEnd - 2)

        $$$LOGINFO("Token length: "_$Length(token))
        $$$LOGINFO("Token inicio: "_$Extract(token,1,30))

        If token = "" {
            Set tSC = $$$ERROR($$$GeneralError, "Token vazio. Resposta: "_responseStr)
            Quit
        }

        // --- 2. Enviar e-mail via Graph API ---
        Set r2 = ##class(%Net.HttpRequest).%New()
        Set r2.Server = "graph.microsoft.com"
        Set r2.Https = 1
        Set r2.Port = 443
        Set r2.SSLConfiguration = "OfficeSSL"

        $$$LOGINFO("Remetente: "_..Remetente)
        $$$LOGINFO("Destinatario: "_pReq.AlertDestination)

        Do r2.SetHeader("Authorization", "Bearer "_token)
        Do r2.SetHeader("Content-Type", "application/json")

        Set payload = {
            "message": {
                "subject": ("Alerta IRIS - "_pReq.SourceConfigName),
                "body": {
                    "contentType": "Text",
                    "content": (pReq.AlertText)
                },
                "toRecipients": [{
                    "emailAddress": {
                        "address": (pReq.AlertDestination)
                    }
                }]
            },
            "saveToSentItems": false
        }

        Set tStream = ##class(%Stream.TmpCharacter).%New()
        Do tStream.Write(payload.%ToJSON())
        Do tStream.Rewind()
        Set r2.EntityBody = tStream

        Set tSC = r2.Post("/v1.0/users/"_..Remetente_"/sendMail")
        If $$$ISERR(tSC) {
            $$$LOGERROR("Erro HTTP ao enviar e-mail: "_$System.Status.GetErrorText(tSC))
            Quit
        }

        Set status = r2.HttpResponse.StatusCode

        If (status < 200) || (status > 299) {
            Set errResp = ""
            While 'r2.HttpResponse.Data.AtEnd {
                Set errResp = errResp _ r2.HttpResponse.Data.Read(32000)
            }
            Set tSC = $$$ERROR($$$GeneralError, "Erro Graph API ("_status_"): "_errResp)
            Quit
        }

        $$$LOGINFO("E-mail enviado via Graph com sucesso! Status: "_status)

    } Catch ex {
        Set tSC = ex.AsStatus()
    }

    Quit tSC
}

}
