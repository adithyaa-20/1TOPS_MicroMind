class c_1701460_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701460_6;
    c_1701460_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z011zx0zxx0zz01z0z1xzzz0zxz1xxzxzzzzxzzxzzzzzxzzzzxzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
