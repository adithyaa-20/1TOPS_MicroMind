class c_1701094_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701094_6;
    c_1701094_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0x0z11x010x0zxzxz0010x0z010zxxxzxxxzzzzxxzxzxzzxxxxzzzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
