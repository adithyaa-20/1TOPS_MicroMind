class c_1703385_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703385_6;
    c_1703385_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx11x110zxx01111x1xzz01z0zxz00xzzzzzzzxxzxzxxxxzxxxzzzxxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
