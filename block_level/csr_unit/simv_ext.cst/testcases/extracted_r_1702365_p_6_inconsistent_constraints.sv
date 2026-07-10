class c_1702365_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702365_6;
    c_1702365_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0zz1x000z0z10x010x1101x01010zxzxxzxzxzzxzzxzzxxxzxxxxzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
