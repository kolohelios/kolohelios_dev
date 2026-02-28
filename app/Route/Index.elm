module Route.Index exposing (ActionData, Data, Model, Msg, route)

import BackendTask exposing (BackendTask)
import FatalError exposing (FatalError)
import Head
import Head.Seo as Seo
import Html
import Html.Attributes as Attr
import Pages.Url
import PagesMsg exposing (PagesMsg)
import RouteBuilder exposing (App, StatelessRoute)
import Shared
import UrlPath
import View exposing (View)


type alias Model =
    {}


type alias Msg =
    ()


type alias RouteParams =
    {}


type alias Data =
    {}


type alias ActionData =
    {}


route : StatelessRoute RouteParams Data ActionData
route =
    RouteBuilder.single
        { head = head
        , data = data
        }
        |> RouteBuilder.buildNoState { view = view }


data : BackendTask FatalError Data
data =
    BackendTask.succeed {}


head :
    App Data ActionData RouteParams
    -> List Head.Tag
head app =
    Seo.summary
        { canonicalUrlOverride = Nothing
        , siteName = "Pacific"
        , image =
            { url = [] |> UrlPath.join |> Pages.Url.fromPath
            , alt = "Pacific Blog"
            , dimensions = Nothing
            , mimeType = Nothing
            }
        , description = "Systems, design & coastal thinking"
        , locale = Nothing
        , title = "Pacific"
        }
        |> Seo.website


view :
    App Data ActionData RouteParams
    -> Shared.Model
    -> View (PagesMsg Msg)
view app shared =
    { title = "Pacific"
    , body =
        [ Html.div [ Attr.class "wrap" ]
            [ Html.div [ Attr.class "hero" ]
                [ Html.h1 [] [ Html.text "Pacific" ]
                , Html.p [] [ Html.text "Systems, design & coastal thinking" ]
                ]
            ]
        ]
    }
