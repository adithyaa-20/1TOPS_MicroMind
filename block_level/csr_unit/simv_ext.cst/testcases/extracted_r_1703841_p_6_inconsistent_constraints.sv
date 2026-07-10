class c_1703841_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703841_6;
    c_1703841_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz011x1z1x0010111x1110z1z0z0zz0zxxxzxzzzzxxzxzzzxzzxzxzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
