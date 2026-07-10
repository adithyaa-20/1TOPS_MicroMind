class c_1702528_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702528_6;
    c_1702528_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxz1x01x0zz00xz100011z0xx0010xzxxzxzzxxxxxxxzzxzzzzzxxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
