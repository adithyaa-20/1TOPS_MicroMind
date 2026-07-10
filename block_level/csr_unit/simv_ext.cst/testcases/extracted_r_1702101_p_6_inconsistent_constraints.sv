class c_1702101_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702101_6;
    c_1702101_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzxz1x110zx1x00z010zzxz0x1x0zx1zxzxxxxxxzxxzxxxzxzxzzzzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
