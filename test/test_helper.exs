ExUnit.start()
Mox.defmock(Integrations.HttpClientMock, for: Integrations.HttpClient)
Mox.defmock(Integrations.Forecaster.ForecasterMock, for: Integrations.ForecasterAPI)

Application.put_env(:ex_meteorology, :forecaster, Integrations.Forecaster.ForecasterMock)
Application.put_env(:ex_meteorology, :http, Integrations.HttpClientMock)
