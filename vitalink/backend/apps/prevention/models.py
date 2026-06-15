import uuid
from django.db import models
from django.conf import settings


class EpidemicAlert(models.Model):
    """Alerte épidémique (publique)."""
    NIVEAU_CHOICES = [
        ('info', 'Information'),
        ('vigilance', 'Vigilance'),
        ('alerte', 'Alerte'),
        ('critique', 'Critique'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    titre = models.CharField(max_length=300)
    message = models.TextField()
    region = models.CharField(max_length=200, blank=True, default='')
    niveau_risque = models.CharField(max_length=20, choices=NIVEAU_CHOICES, default='info')
    actif = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Alerte épidémique'
        verbose_name_plural = 'Alertes épidémiques'
        ordering = ['-created_at']

    def __str__(self):
        return f"[{self.get_niveau_risque_display()}] {self.titre}"


class VaccinationRecord(models.Model):
    """Carnet de vaccination d'un utilisateur."""
    STATUT_CHOICES = [
        ('a_jour', 'À jour'),
        ('a_renouveler', 'À renouveler'),
        ('en_retard', 'En retard'),
        ('campagne', 'Campagne en cours'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='vaccinations',
    )
    nom_vaccin = models.CharField(max_length=200)
    statut = models.CharField(max_length=20, choices=STATUT_CHOICES, default='a_jour')
    date_administration = models.DateField(null=True, blank=True)
    date_rappel = models.DateField(null=True, blank=True)
    notes = models.TextField(blank=True, default='')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Vaccination'
        verbose_name_plural = 'Vaccinations'
        ordering = ['-date_rappel', 'nom_vaccin']

    def __str__(self):
        return f"{self.nom_vaccin} - {self.get_statut_display()}"


class PreventionTip(models.Model):
    """Conseil de prévention (public)."""
    CATEGORIE_CHOICES = [
        ('paludisme', 'Paludisme'),
        ('hygiene', 'Hygiène'),
        ('eau', 'Eau potable'),
        ('nutrition', 'Nutrition'),
        ('vaccination', 'Vaccination'),
        ('general', 'Général'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    titre = models.CharField(max_length=300)
    conseil = models.TextField()
    categorie = models.CharField(max_length=30, choices=CATEGORIE_CHOICES, default='general')
    icon = models.CharField(max_length=50, blank=True, default='')
    actif = models.BooleanField(default=True)
    ordre = models.IntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'Conseil de prévention'
        verbose_name_plural = 'Conseils de prévention'
        ordering = ['ordre', 'titre']

    def __str__(self):
        return f"[{self.get_categorie_display()}] {self.titre}"
