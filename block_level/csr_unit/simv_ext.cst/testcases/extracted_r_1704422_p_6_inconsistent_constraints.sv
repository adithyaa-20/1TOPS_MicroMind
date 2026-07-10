class c_1704422_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704422_6;
    c_1704422_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0101zx1x01x00zx0zxx10zz100zz0xxzzzzzzzxzzzxxxzxxzxzzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
