class c_1701448_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701448_6;
    c_1701448_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00x0x01zz111x1z0111z00xx1x01x0zzzxxxzzzxxzzxzxxxxzxxzzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
