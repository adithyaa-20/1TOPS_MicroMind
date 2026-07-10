class c_1702000_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702000_6;
    c_1702000_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xz00xxz1x0zx0z0z1101xzx111xxz1zxxzzzxzzzzxxxzxxxzxxxzxxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
