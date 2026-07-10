class c_1702673_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702673_6;
    c_1702673_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzx1xzz0z10xxzxx101x0z10011x11zxxzzxzzzxzxxxzzzzxzzzzxxxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
