class c_1702369_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702369_6;
    c_1702369_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx0xx1z0x01x10xz110x01xx10xx10zxxzzxxzzzzzzxzzzzzxzxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
