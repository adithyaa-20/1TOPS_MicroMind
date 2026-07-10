class c_1702141_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702141_6;
    c_1702141_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xz110zxx00zxzx00100x0z00x01z1zxzxzzxzzzzxxzxzzzxzzxzxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
