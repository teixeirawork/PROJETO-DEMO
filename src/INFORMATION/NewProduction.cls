Class INFORMATION.NewProduction Extends Ens.Production
{

XData ProductionDefinition
{
<Production Name="INFORMATION.NewProduction" TestingEnabled="true" LogGeneralTraceEvents="false">
  <Description></Description>
  <ActorPoolSize>2</ActorPoolSize>
  <Setting Target="Adapter" Name="AlertNotificationManager">Msg.Alert.Email.Smtp</Setting>
  <Setting Target="Adapter" Name="AlertNotificationOperation">Msg.Alert.Email.Smtp</Setting>
  <Item Name="INFORMATION.EmailAlertProcess" Category="" ClassName="INFORMATION.EmailAlertProcess" PoolSize="1" Enabled="true" Foreground="false" Comment="" LogTraceEvents="true" Schedule="">
  </Item>
  <Item Name="Ens.Alert" Category="" ClassName="INFORMATION.GraphMail" PoolSize="1" Enabled="true" Foreground="false" Comment="" LogTraceEvents="false" Schedule="">
  </Item>
</Production>
}

}
