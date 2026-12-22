from django.urls import path
from . import views

urlpatterns = [
    path("bootstrap/", views.bootstrap, name="bootstrap"),
    path("assessments/", views.assessments, name="assessments"),
    path("results/", views.results, name="results"),
    path("attendance/", views.attendance, name="attendance"),
    path("attendance/<int:attendance_id>/", views.attendance_detail, name="attendance-detail"),
]