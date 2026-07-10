class c_1701567_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701567_6;
    c_1701567_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1010z0x0zzxzzzz1xz10110xzzzz1zxxzxzxxxzzzzzxxxzxzzxxxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
