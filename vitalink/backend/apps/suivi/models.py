import uuid
from django.db import models
from django.conf import settings


class Medication(models.Model):
    """Médicament pris par l'utilisateur (suivi chronique)."""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='medications',
    )
    nom = models.CharField(max_length=200)
    dosage = models.CharField(max_length=100, help_text="Ex: 500mg")
    frequence = models.CharField(max_length=200, help_text="Ex: 2 fois par jour")
    heure_prevue = models.TimeField(help_text="Heure de prise prévue")
    est_pris = models.BooleanField(default=False)
    date = models.DateField(auto_now_add=True)
    notes = models.TextField(blank=True, default='')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Médicament'
        verbose_name_plural = 'Médicaments'
        ordering = ['-date', 'heure_prevue']

    def __str__(self):
        return f"{self.nom} ({self.dosage}) - {self.date}"


class VitalSign(models.Model):
    """Mesure de signes vitaux (glycémie, tension, poids, etc.)."""
    TYPE_CHOICES = [
        ('glycemie', 'Glycémie'),
        ('tension', 'Tension artérielle'),
        ('poids', 'Poids'),
        ('temperature', 'Température'),
        ('frequence_cardiaque', 'Fréquence cardiaque'),
        ('saturation', 'Saturation O2'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='vital_signs',
    )
    type_mesure = models.CharField(max_length=30, choices=TYPE_CHOICES)
    valeur = models.FloatField()
    unite = models.CharField(max_length=20, default='')
    date_prise = models.DateTimeField()
    notes = models.TextField(blank=True, default='')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'Signe vital'
        verbose_name_plural = 'Signes vitaux'
        ordering = ['-date_prise']

    def __str__(self):
        return f"{self.get_type_mesure_display()}: {self.valeur} {self.unite}"


class MedicalAppointment(models.Model):
    """Rendez-vous médical."""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='appointments',
    )
    medecin = models.CharField(max_length=200)
    specialite = models.CharField(max_length=200, blank=True, default='')
    lieu = models.CharField(max_length=300)
    date_rendez_vous = models.DateTimeField()
    notes = models.TextField(blank=True, default='')
    est_termine = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Rendez-vous médical'
        verbose_name_plural = 'Rendez-vous médicaux'
        ordering = ['date_rendez_vous']

    def __str__(self):
        return f"{self.medecin} - {self.date_rendez_vous.strftime('%d/%m/%Y %H:%M')}"
