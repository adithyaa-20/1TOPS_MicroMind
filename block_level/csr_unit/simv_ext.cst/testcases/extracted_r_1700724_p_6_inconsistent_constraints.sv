class c_1700724_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700724_6;
    c_1700724_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1001x1xz001110x1011x0x1z0zxx1zxxxzzzzzzxzxzxzzzzxzxzzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
