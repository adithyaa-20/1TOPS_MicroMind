class c_1702516_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702516_6;
    c_1702516_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx10z1x00x001x11z0x00x0x0zzx11z1zxzxxzzxxxxzzxzxxzzxxzzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
