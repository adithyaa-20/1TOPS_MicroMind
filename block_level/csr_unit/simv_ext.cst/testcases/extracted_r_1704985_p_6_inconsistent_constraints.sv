class c_1704985_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704985_6;
    c_1704985_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0zx1zzx1zzxzx0x000z1x0zz1x1zxxxzxxzzxxzxzzxxzzzxxzxzzxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
