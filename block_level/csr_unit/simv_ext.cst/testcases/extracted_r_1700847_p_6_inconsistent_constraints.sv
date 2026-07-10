class c_1700847_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700847_6;
    c_1700847_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz01z1zzx0zzx0100zxzx1z1z0z0zzzxzxzzzzxzzzzzzxxzzzzxxxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
