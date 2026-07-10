class c_1701750_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701750_6;
    c_1701750_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0zz111zz0xz01x0z00z1x1zz11zz1xxxzzxxxzxzxxxxzzzxxzzxxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
