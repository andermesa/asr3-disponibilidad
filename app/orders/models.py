from django.db import models
class Order(models.Model):
    STATUS_CHOICES=[('created','Created'),('paid','Paid'),('shipped','Shipped'),('delivered','Delivered'),('cancelled','Cancelled')]
    order_id=models.CharField(max_length=32, unique=True)
    status=models.CharField(max_length=16, choices=STATUS_CHOICES, default='created')
    assigned_to=models.CharField(max_length=64, null=True, blank=True)
    updated_at=models.DateTimeField(auto_now=True)
    def __str__(self): return f"{self.order_id} ({self.status})"
