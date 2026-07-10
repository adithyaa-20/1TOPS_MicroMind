class c_1700907_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700907_6;
    c_1700907_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xxxz0z1x00xxx0zxx00zx00z110xzxxzzzzzxzxzxzxxxzxxxzzxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
