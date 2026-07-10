class c_1702449_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702449_6;
    c_1702449_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx101x010z010z00zzz1z01xxx0xz10xzxzzxxxzzzzxzxxxxzzzxzxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
