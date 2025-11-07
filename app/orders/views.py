import random
from django.db import transaction
from django.http import JsonResponse
from django.views.decorators.http import require_http_methods
from .models import Order

def health(request): return JsonResponse({'status':'ok'})

@require_http_methods(['GET'])
def list_unassigned(request):
    qs=Order.objects.filter(assigned_to__isnull=True).order_by('-updated_at')[:100]
    return JsonResponse({'count':qs.count(),'orders':[o.order_id for o in qs]})

@require_http_methods(['POST'])
@transaction.atomic
def update_order(request):
    try:
        data=request.POST or {}
        oid=data.get('order_id')
        if not oid: return JsonResponse({'error':'order_id required'}, status=400)
        status=data.get('status', random.choice(['created','paid','shipped','delivered','cancelled']))
        assigned=data.get('assigned_to')
        o,_=Order.objects.get_or_create(order_id=oid)
        o.status=status
        o.assigned_to=None if assigned=='none' else (assigned or o.assigned_to)
        o.save()
        return JsonResponse({'ok':True})
    except Exception as e:
        return JsonResponse({'error':str(e)}, status=500)
