from app.main import app, root


def test_root_returns_service_name():
    assert root() == {"service": "recommender"}


def test_root_route_is_registered():
    assert "/" in {route.path for route in app.routes}
