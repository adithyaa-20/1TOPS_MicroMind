class c_246_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_246_6;
    c_246_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1101x0x00zzxzx000zx0xzxxzx0xzxzzzxzzzxzzzzzzxxxxzzxxxzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
