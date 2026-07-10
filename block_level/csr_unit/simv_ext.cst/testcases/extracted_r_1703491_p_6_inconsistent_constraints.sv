class c_1703491_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703491_6;
    c_1703491_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000010x00x0110zxx0z01z1x1x0z1z0xxzxzxxxzxzzxzzxxxzzzzxxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
