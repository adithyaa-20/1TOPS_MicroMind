class c_1702352_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702352_6;
    c_1702352_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0xxz1z011x010z11x0z1z1101z11z0zxzzzzxxzzzzzxxzxxzzzxzzxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
