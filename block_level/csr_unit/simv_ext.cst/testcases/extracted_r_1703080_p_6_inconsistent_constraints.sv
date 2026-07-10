class c_1703080_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703080_6;
    c_1703080_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xxx10011xx11z0xx0xxxzzzxz0zxxxzzzzzxxzxxxxxxzxzzxxxxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
