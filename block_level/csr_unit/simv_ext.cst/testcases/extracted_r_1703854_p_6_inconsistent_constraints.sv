class c_1703854_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703854_6;
    c_1703854_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1xz01xxz1xx11xzx110xz1zz0z1zxzzxxzzzxzxxzxzzxxxzzzxzzxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
