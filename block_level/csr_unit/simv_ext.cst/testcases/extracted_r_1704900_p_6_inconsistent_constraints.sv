class c_1704900_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704900_6;
    c_1704900_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0zxzxxz1x10x0x011z0zz1zzzxz01zzxzxzxxzxzzzxzzzzxxxzxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
