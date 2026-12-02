class_name BipSrcRest
## Bip animasyonlarının (assets/models/bip/bip_anims.res, Mixamo) kaydedildiği eski iskeletin dinlenme dönüşleri.
## Animasyonlar başka iskelete aktarılırken her kemiğin bu duruşa göre dönüşü hesaplanır (BipAlt._retarget).
## Üretici: eski modelden tek seferlik çıkarıldı (tools/anim/bip_src_rest.json). Yalnızca sayılar; model değil.

const BONES := {
	"mixamorig_Head": ["mixamorig_Neck", Quaternion(0.0000000, 0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_HeadTop_End": ["mixamorig_Head", Quaternion(0.0000000, 0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_Hips": ["", Quaternion(0.0000000, 0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_LeftArm": ["mixamorig_LeftShoulder", Quaternion(0.3983424, 0.1275389, -0.0560383, 0.9065964)],
	"mixamorig_LeftFoot": ["mixamorig_LeftLeg", Quaternion(0.5473614, -0.1913463, 0.1302271, 0.8042530)],
	"mixamorig_LeftForeArm": ["mixamorig_LeftArm", Quaternion(0.0179874, 0.0010889, 0.0604171, 0.9980106)],
	"mixamorig_LeftHand": ["mixamorig_LeftForeArm", Quaternion(0.0000000, -0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_LeftLeg": ["mixamorig_LeftUpLeg", Quaternion(-0.1009974, 0.0022515, -0.0221729, 0.9946370)],
	"mixamorig_LeftShoulder": ["mixamorig_Spine2", Quaternion(-0.5591631, -0.4294401, 0.5706320, -0.4210666)],
	"mixamorig_LeftToeBase": ["mixamorig_LeftFoot", Quaternion(0.2965966, -0.0841962, 0.0262612, 0.9509215)],
	"mixamorig_LeftToe_End": ["mixamorig_LeftToeBase", Quaternion(0.0000000, 0.0000000, -0.0000000, 1.0000000)],
	"mixamorig_LeftUpLeg": ["mixamorig_Hips", Quaternion(0.0000000, -0.0129278, 0.9999164, 0.0000000)],
	"mixamorig_Neck": ["mixamorig_Spine2", Quaternion(0.0600332, 0.0000000, 0.0000000, 0.9981964)],
	"mixamorig_RightArm": ["mixamorig_RightShoulder", Quaternion(0.3971734, -0.0919169, 0.0400185, 0.9122517)],
	"mixamorig_RightFoot": ["mixamorig_RightLeg", Quaternion(0.5367416, 0.2013187, -0.1336664, 0.8084012)],
	"mixamorig_RightForeArm": ["mixamorig_RightArm", Quaternion(0.0231674, -0.0010839, -0.0467219, 0.9986386)],
	"mixamorig_RightHand": ["mixamorig_RightForeArm", Quaternion(-0.0000000, 0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_RightLeg": ["mixamorig_RightUpLeg", Quaternion(-0.1010025, -0.0022513, 0.0221704, 0.9946366)],
	"mixamorig_RightShoulder": ["mixamorig_Spine2", Quaternion(0.5501575, -0.4365710, 0.5778620, 0.4157018)],
	"mixamorig_RightToeBase": ["mixamorig_RightFoot", Quaternion(0.3069248, 0.0880144, -0.0285189, 0.9472261)],
	"mixamorig_RightToe_End": ["mixamorig_RightToeBase", Quaternion(0.0000000, -0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_RightUpLeg": ["mixamorig_Hips", Quaternion(0.0000000, -0.0131673, 0.9999133, 0.0000000)],
	"mixamorig_Spine": ["mixamorig_Hips", Quaternion(-0.0600332, 0.0000000, 0.0000000, 0.9981964)],
	"mixamorig_Spine1": ["mixamorig_Spine", Quaternion(0.0000000, 0.0000000, 0.0000000, 1.0000000)],
	"mixamorig_Spine2": ["mixamorig_Spine1", Quaternion(0.0000000, 0.0000000, 0.0000000, 1.0000000)],
}
