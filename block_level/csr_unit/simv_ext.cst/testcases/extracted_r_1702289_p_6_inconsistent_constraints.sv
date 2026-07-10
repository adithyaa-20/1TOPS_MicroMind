class c_1702289_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702289_6;
    c_1702289_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx0zxxxx0zz11x0z1x00zx0010z0xxzzxzzzzzxxxzxxzxzxzxxzzzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
