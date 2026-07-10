class c_1702645_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702645_6;
    c_1702645_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxzx1x01xxzxz101zzx0zzzxzzz1xxzzxzzxzzzxzzzzxxzxzxzzzzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
