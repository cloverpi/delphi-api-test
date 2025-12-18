program API;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  REST.Client,
  REST.Types,
  IPPeerClient;

function HttpGetJson(const Url: string): TJSONValue;
var
  Client: TRESTClient;
  Request: TRESTRequest;
  Response: TRESTResponse;
begin
  Client := TRESTClient.Create(Url);
  Request := TRESTRequest.Create(nil);
  Response := TRESTResponse.Create(nil);
  try
    Request.Client := Client;
    Request.Response := Response;
    Request.Method := rmGET;

    Request.Execute;

    if (Response.StatusCode < 200) or (Response.StatusCode >= 300) then
      raise Exception.CreateFmt('HTTP %d: %s', [Response.StatusCode, Response.StatusText]);

    Result := TJSONObject.ParseJSONValue(Response.Content);
    if Result = nil then
      raise Exception.Create('Response was not valid JSON.');
  finally
    Response.Free;
    Request.Free;
    Client.Free;
  end;
end;

procedure Main;
var
  Json: TJSONValue;
  Obj: TJSONObject;
  Name: string;
  UserId: Integer;
begin
  Json := HttpGetJson('http://127.0.0.1:3000/user/1');
  try
    if not (Json is TJSONObject) then
      raise Exception.Create('Expected JSON object.');

    Obj := TJSONObject(Json);

    UserId := Obj.GetValue<Integer>('userId');
    Name := Obj.GetValue<string>('name');

    Writeln('userId = ', UserId);
    Writeln('Name  = ', Name);
  finally
    Json.Free;
  end;
end;

begin
  try
    Main;
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.

