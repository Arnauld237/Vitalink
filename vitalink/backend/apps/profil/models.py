import uuid
from django.db import models
from django.conf import settings
from django.utils.translation import gettext_lazy as _


class Profil(models.Model):
    """Profil médical du patient VitaLink."""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='profil',
    )
    
    # Identité
    prenom = models.CharField(_("Prénom"), max_length=100, blank=True, default='')
    nom = models.CharField(_("Nom"), max_length=100, blank=True, default='')
    date_naissance = models.DateField(_("Date de naissance"), null=True, blank=True)
    
    SEXE_CHOICES = [('M', _('Masculin')), ('F', _('Féminin'))]
    sexe = models.CharField(_("Sexe"), max_length=1, choices=SEXE_CHOICES, null=True, blank=True)
    photo_url = models.URLField(_("URL de la photo"), blank=True, null=True)
    
    # Informations médicales vitales
    GROUPE_CHOICES = [
        ('A+', 'A+'), ('A-', 'A-'), ('B+', 'B+'), ('B-', 'B-'),
        ('AB+', 'AB+'), ('AB-', 'AB-'), ('O+', 'O+'), ('O-', 'O-'),
    ]
    groupe_sanguin = models.CharField(_("Groupe sanguin"), max_length=3, choices=GROUPE_CHOICES, null=True, blank=True)
    rhesus = models.CharField(_("Rhésus"), max_length=1, null=True, blank=True)
    
    allergies_medicamenteuses = models.JSONField(_("Allergies médicamenteuses"), default=list, blank=True)
    allergies_alimentaires = models.JSONField(_("Allergies alimentaires"), default=list, blank=True)
    antecedents_medicaux = models.JSONField(_("Antécédents médicaux"), default=list, blank=True)
    traitements_en_cours = models.JSONField(_("Traitements en cours"), default=list, blank=True)
    
    # Contacts
    medecin_traitant = models.CharField(_("Médecin traitant"), max_length=200, blank=True, null=True)
    medecin_traitant_telephone = models.CharField(_("Téléphone médecin"), max_length=20, blank=True, null=True)
    contact_urgence_nom = models.CharField(_("Contact urgence nom"), max_length=200, blank=True, null=True)
    contact_urgence_telephone = models.CharField(_("Contact urgence téléphone"), max_length=20, blank=True, null=True)
    contact_urgence_relation = models.CharField(_("Contact urgence relation"), max_length=100, blank=True, null=True)
    
    # Pathologies chroniques
    has_diabete = models.BooleanField(default=False)
    has_hypertension = models.BooleanField(default=False)
    has_vih = models.BooleanField(default=False)
    has_tuberculose = models.BooleanField(default=False)
    has_asthme = models.BooleanField(default=False)
    has_epilepsie = models.BooleanField(default=False)
    autres_pathologies = models.JSONField(_("Autres pathologies"), default=list, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = _("Profil médical")
        verbose_name_plural = _("Profils médicaux")

    def __str__(self):
        return f"{self.prenom} {self.nom}" if self.prenom or self.nom else str(self.id)

    @property
    def nom_complet(self):
        return f"{self.prenom} {self.nom}".strip()

    @property
    def age(self):
        if not self.date_naissance:
            return None
        from datetime import date
        today = date.today()
        return today.year - self.date_naissance.year - (
            (today.month, today.day) < (self.date_naissance.month, self.date_naissance.day)
        )
