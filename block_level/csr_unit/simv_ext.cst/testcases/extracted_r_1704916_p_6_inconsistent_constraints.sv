class c_1704916_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704916_6;
    c_1704916_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11zx1010001x1xxx00x000x0011zzzzzzxxzzxxzzxxxxzzzzxxzzzxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
