class c_1704611_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704611_6;
    c_1704611_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1z00101x00z0xxzz1xz10zz0xz01x0xxxzxzzxxxxxxxxzzxxzzzzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
