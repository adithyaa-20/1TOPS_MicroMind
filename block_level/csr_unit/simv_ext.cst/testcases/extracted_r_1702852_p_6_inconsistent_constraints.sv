class c_1702852_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702852_6;
    c_1702852_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0011zx1111x1100111z0xzx0110xxzzxzxzxxxxxzxxzzxxxzzzzzxzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
