class c_1704759_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704759_6;
    c_1704759_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0x0x010010z0z0x1x0xz10xx0010zzzxxzxxxzxzxzxxzzxxxxxzzzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
