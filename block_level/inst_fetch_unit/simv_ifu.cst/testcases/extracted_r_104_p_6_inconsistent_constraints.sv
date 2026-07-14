class c_104_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_104_6;
    c_104_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1x0z100zx0110xzz01zzxzz1zxxx0zxzxzxxxxxzzxxzzzzzzzzzxxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
