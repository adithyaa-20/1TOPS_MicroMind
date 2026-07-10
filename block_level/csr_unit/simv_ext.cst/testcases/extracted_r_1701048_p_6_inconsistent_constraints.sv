class c_1701048_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701048_6;
    c_1701048_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001zxzzx0110x111x0xzx0z01xzx1z0xxzxzzxzxxzzzxxxzxxzxzxxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
