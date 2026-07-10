class c_1704813_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704813_6;
    c_1704813_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zzx1z1z101z01110z0x00x000zxzz1zzxzzzxxzxxzzxxzxxxzxxzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
