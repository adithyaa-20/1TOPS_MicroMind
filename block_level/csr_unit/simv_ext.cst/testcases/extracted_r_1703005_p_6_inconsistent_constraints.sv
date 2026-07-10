class c_1703005_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703005_6;
    c_1703005_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z1xx0x0x0zz01z01x0011x1z0x0x1xxzzzzzxxzxzzxxzxzxzxxxzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
