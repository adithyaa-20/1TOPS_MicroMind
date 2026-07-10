class c_1701415_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701415_6;
    c_1701415_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z01zz11xz00z10zz0zxx0x011z000z1zxxxxzxxzzxxzxxxxzxzxzzxxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
