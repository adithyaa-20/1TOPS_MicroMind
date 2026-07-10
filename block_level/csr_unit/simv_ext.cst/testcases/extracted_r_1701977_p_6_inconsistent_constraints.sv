class c_1701977_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701977_6;
    c_1701977_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1110001zx0xz0zxxx01z1xxxx1x0001xzxzxxzzzzxxxzxzzzzxxzxxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
