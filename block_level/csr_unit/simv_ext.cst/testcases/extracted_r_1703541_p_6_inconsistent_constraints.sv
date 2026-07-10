class c_1703541_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703541_6;
    c_1703541_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0zzzz1x11x1z1x11x11x1010z100xxzzxzxzzxzzzxzzzzxxzxzxzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
