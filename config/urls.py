from django.urls import include, path
from core import views

urlpatterns = [
    path("", views.home, name="home"),
    path("api/", include("core.urls")),
]