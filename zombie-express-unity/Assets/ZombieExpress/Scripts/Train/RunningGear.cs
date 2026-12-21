using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Drives the locomotive's wheels and rods from the distance rolled. Everything is measured from the
    /// model's rest pose (Tools/loco/model.js): the coupling rod's origin sits on the centre crank pin and the
    /// crosshead's origin on the piston axis, so crank radius, phase and rod length need no constants here.
    /// Model space: the engine's nose points down local -Z, up is +Y.
    /// </summary>
    public class RunningGear
    {
        class Side
        {
            public Transform Coupling, Main, Cross;
            public Vector3 CouplingRest, MainRest, CrossRest;
            public float Crank, Phase, RodLength, Height, Tilt0;
        }

        const float BigRadius = 0.78f, SmallRadius = 0.42f;
        readonly List<Transform> _big = new List<Transform>(), _small = new List<Transform>();
        readonly List<Side> _sides = new List<Side>();
        readonly float _scale;
        float _metres;

        public RunningGear(Transform model)
        {
            foreach (Transform t in model.GetComponentsInChildren<Transform>())
            {
                if (t.name.StartsWith("Wheel_")) _big.Add(t);
                else if (t.name.StartsWith("SmallWheel_")) _small.Add(t);
            }
            _scale = _big.Count > 0 ? Mathf.Max(0.01f, _big[0].parent.lossyScale.y) : 1f;
            var centre = Art.FindDeep(model, "Wheel_1");
            if (!centre) return;
            foreach (string id in new[] { "L", "R" })
            {
                var s = new Side
                {
                    Coupling = Art.FindDeep(model, "SideRod_" + id),
                    Main = Art.FindDeep(model, "MainRod_" + id),
                    Cross = Art.FindDeep(model, "Crosshead_" + id)
                };
                if (!s.Coupling || !s.Main || !s.Cross) continue;
                s.CouplingRest = s.Coupling.localPosition;
                s.MainRest = s.Main.localPosition;
                s.CrossRest = s.Cross.localPosition;
                Vector3 pin = s.CouplingRest - centre.localPosition;
                s.Crank = new Vector2(pin.y, pin.z).magnitude;
                s.Phase = Mathf.Atan2(pin.y, -pin.z);
                Vector3 rod = s.CrossRest - s.MainRest;
                s.RodLength = new Vector2(rod.y, rod.z).magnitude;
                s.Height = s.CrossRest.y - centre.localPosition.y;
                s.Tilt0 = Mathf.Atan2(rod.y, -rod.z);
                _sides.Add(s);
            }
        }

        /// <summary>Roll the engine forward by a distance in world metres.</summary>
        public void Roll(float metres)
        {
            if (metres == 0f) return;
            // one full turn of both wheel sizes brings every part back, so the angle never loses precision
            _metres = Mathf.Repeat(_metres + metres / _scale, 2f * Mathf.PI * BigRadius * 7f);
            float turn = _metres / BigRadius;
            foreach (var w in _big) w.localRotation = Quaternion.Euler(-turn * Mathf.Rad2Deg, 0, 0);
            foreach (var w in _small) w.localRotation = Quaternion.Euler(-_metres / SmallRadius * Mathf.Rad2Deg, 0, 0);
            foreach (var s in _sides)
            {
                float a = s.Phase - turn;                       // rolling forward carries the top of the wheel forward
                float up = s.Crank * Mathf.Sin(a), ahead = s.Crank * Mathf.Cos(a);
                float up0 = s.Crank * Mathf.Sin(s.Phase), ahead0 = s.Crank * Mathf.Cos(s.Phase);
                var move = new Vector3(0, up - up0, -(ahead - ahead0));
                s.Coupling.localPosition = s.CouplingRest + move;
                s.Main.localPosition = s.MainRest + move;
                float rise = s.Height - up, reach = Mathf.Sqrt(Mathf.Max(0f, s.RodLength * s.RodLength - rise * rise));
                float rise0 = s.Height - up0, reach0 = Mathf.Sqrt(Mathf.Max(0f, s.RodLength * s.RodLength - rise0 * rise0));
                s.Main.localRotation = Quaternion.Euler((Mathf.Atan2(rise, reach) - s.Tilt0) * Mathf.Rad2Deg, 0, 0);
                s.Cross.localPosition = s.CrossRest + new Vector3(0, 0, -(ahead + reach - ahead0 - reach0));
            }
        }
    }
}
