class c_1704541_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704541_6;
    c_1704541_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzxzx0000x0x011xx0z001xxx01x11xzzxxxzzxxxzxzxzxzzxzzxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
