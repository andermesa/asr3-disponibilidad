from django.urls import path
from . import views
urlpatterns=[path('health-check', views.health), path('orders/unassigned', views.list_unassigned), path('orders/update', views.update_order)]
