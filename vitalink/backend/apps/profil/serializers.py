from rest_framework import serializers
from .models import Profil


class ProfilSerializer(serializers.ModelSerializer):
    """Sérialiseur pour le profil médical."""
    
    nom_complet = serializers.ReadOnlyField()
    age = serializers.ReadOnlyField()
    user_id = serializers.UUIDField(source='user.id', read_only=True)

    class Meta:
        model = Profil
        fields = [
            'id', 'user_id', 'prenom', 'nom', 'nom_complet', 'date_naissance', 'sexe',
            'photo_url', 'groupe_sanguin', 'rhesus', 'age',
            'allergies_medicamenteuses', 'allergies_alimentaires',
            'antecedents_medicaux', 'traitements_en_cours',
            'medecin_traitant', 'medecin_traitant_telephone',
            'contact_urgence_nom', 'contact_urgence_telephone', 'contact_urgence_relation',
            'has_diabete', 'has_hypertension', 'has_vih', 'has_tuberculose',
            'has_asthme', 'has_epilepsie', 'autres_pathologies',
            'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']
