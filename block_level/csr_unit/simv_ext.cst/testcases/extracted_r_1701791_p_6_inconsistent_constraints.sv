class c_1701791_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701791_6;
    c_1701791_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zz1xzz000z1z1101z1zx1zxz010z1xzxxxzzxxxzzxzzzzzxzxzxzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
