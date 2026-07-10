class c_1701853_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701853_6;
    c_1701853_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx10z1zz10xxxz1x100xzx1zxxz10xzxzzxzzxzxxzzzzzxzzxzxzxzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
