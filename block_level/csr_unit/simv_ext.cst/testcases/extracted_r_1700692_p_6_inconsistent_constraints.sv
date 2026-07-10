class c_1700692_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700692_6;
    c_1700692_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x00x010x1zzxx0xzz1zxxxx111x0zxzzxxzzzxxzzxxzxzxxzzxzxxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
