class c_1704621_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704621_6;
    c_1704621_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx110xz1x01xz11xzxz0x110zx0z01zzxxxxxxzzxzxzzzzzxzxxzzxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
