class c_1700333_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700333_6;
    c_1700333_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzzx000xz0z1zxx0010z1z101x0zx0xxxzxxzxzzzzxxxxxxxxxzxzzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
