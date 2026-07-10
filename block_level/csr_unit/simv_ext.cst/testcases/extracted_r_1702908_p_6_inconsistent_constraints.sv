class c_1702908_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702908_6;
    c_1702908_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzzx0xxxxz10100xzz1zx001zx100xxxzzxxxxxzzxxzzzxxzzzxxxzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
