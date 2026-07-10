class c_1701264_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701264_6;
    c_1701264_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1110z0x0xzzzx001z1zz01z010x110xzxxzzzxxxzzzxxzxxzxxxxxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
