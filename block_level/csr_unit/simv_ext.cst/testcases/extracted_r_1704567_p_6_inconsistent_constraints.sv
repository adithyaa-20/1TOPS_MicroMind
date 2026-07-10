class c_1704567_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704567_6;
    c_1704567_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx010001xxx0z1x01zxzxz1x01zzz1xxzxxxzxzzzzxzxxxzxzzxzzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
