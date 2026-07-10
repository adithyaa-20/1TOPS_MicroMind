class c_1704972_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704972_6;
    c_1704972_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011zzxx0zz0x010010xxx10zz1x1x0zxzzxzxzxxzxzzxxxxzzzxzzzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
