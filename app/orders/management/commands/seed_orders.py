from django.core.management.base import BaseCommand
from orders.models import Order
import random, string
class Command(BaseCommand):
    help='Seed random orders'
    def add_arguments(self, parser): parser.add_argument('--count', type=int, default=1000)
    def handle(self, *a, **o):
        n=o['count']
        for _ in range(n):
            oid='ORD-'+''.join(random.choices(string.ascii_uppercase+string.digits, k=8))
            Order.objects.get_or_create(order_id=oid)
        self.stdout.write(self.style.SUCCESS(f'Seeded {n} orders'))
