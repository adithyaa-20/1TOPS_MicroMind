class c_1702468_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702468_6;
    c_1702468_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10100zx1xzx00zzzz1x01zx00zz11001xzxzxxzxxxxxxzxzzzxxzzzzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
