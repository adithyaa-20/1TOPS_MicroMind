class c_1702788_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702788_6;
    c_1702788_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxz01z1z1z0zxxz1zzxxxxz0110x11zxxzxzzzzxxzzxzxzzxxzxzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
